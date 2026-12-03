import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// The audio returned by POST /generate + GET /audio/{id}.
class SupertonicAudio {
  const SupertonicAudio({
    required this.id,
    required this.file,
    required this.bytes,
    required this.elapsed,
  });

  final String id;
  final File file;
  final int bytes;
  final Duration elapsed;
}

/// A readable error for the UI.
class SupertonicApiException implements Exception {
  SupertonicApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Talks to final_api.py.
///
/// The whole protocol is two calls:
///   1) POST /generate  -> {"id": "..."}
///   2) GET  /audio/id  -> WAV bytes
class SupertonicApi {
  /// Shown in the app's Server address field.
  static const String defaultHost = '127.0.0.1:8025';

  /// The default used on the Android emulator.
  static const String defaultBaseUrl = 'http://$defaultHost';

  /// Turns whatever the user typed into a clean base URL.
  ///
  /// The user only has to type the address, not the scheme or port:
  ///
  ///   192.168.1.3               -> http://192.168.1.3:8025
  ///   192.168.1.3:8025          -> http://192.168.1.3:8025
  ///   http://192.168.1.3:8025/  -> http://192.168.1.3:8025
  static String normalizeBaseUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return defaultBaseUrl;

    final withScheme = trimmed.contains('://') ? trimmed : 'http://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null || uri.host.isEmpty) {
      return withScheme.replaceAll(RegExp(r'/+$'), '');
    }

    final scheme = uri.scheme.isEmpty ? 'http' : uri.scheme;
    final port = uri.hasPort
        ? uri.port
        : (scheme == 'https' ? null : 8025);

    return Uri(
      scheme: scheme,
      userInfo: uri.userInfo,
      host: uri.host,
      port: port,
      path: uri.path.replaceAll(RegExp(r'/+$'), ''),
    ).toString();
  }

  static Future<SupertonicAudio> generate({
    required String baseUrl,
    required String text,
    required String voice,
    required String lang,
  }) async {
    final base = normalizeBaseUrl(baseUrl);

    final client = http.Client();
    final stopwatch = Stopwatch()..start();

    try {
      final response = await client
          .post(
            Uri.parse('$base/generate'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'text': text,
              'voice_type': voice,
              'lang': lang,
            }),
          )
          .timeout(const Duration(minutes: 5));

      if (response.statusCode != 200) {
        throw SupertonicApiException(_serverMessage(response.body));
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final id = data['id'] as String;

      final audio = await client
          .get(Uri.parse('$base/audio/$id'))
          .timeout(const Duration(minutes: 2));

      if (audio.statusCode != 200) {
        throw SupertonicApiException(
          'The audio download failed (HTTP ${audio.statusCode}).',
        );
      }

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/supertonic_$id.wav');
      await file.writeAsBytes(audio.bodyBytes, flush: true);

      return SupertonicAudio(
        id: id,
        file: file,
        bytes: audio.bodyBytes.length,
        elapsed: stopwatch.elapsed,
      );
    } on http.ClientException catch (error) {
      throw SupertonicApiException(
        'Cannot reach $base\n${error.message}\n\n'
        'Start the API with final_api.py on port 8025, then run:\n'
        'adb reverse tcp:8025 tcp:8025',
      );
    } on SocketException {
      throw SupertonicApiException(
        'Cannot reach $base. Is final_api.py running on port 8025?',
      );
    } on TimeoutException {
      throw SupertonicApiException(
        'The server took too long to answer. Try a shorter text.',
      );
    } finally {
      client.close();
    }
  }

  static String _serverMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } catch (_) {
      // Not JSON, fall through to the generic message.
    }
    return 'The server rejected the request.';
  }
}
