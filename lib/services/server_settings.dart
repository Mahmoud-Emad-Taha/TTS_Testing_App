import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Remembers the server address in a small text file so it survives restarts.
///
/// Everything here fails silently: a missing settings file is not an error, and
/// the app still works with the default address.
class ServerSettings {
  static const String _fileName = 'server_address.txt';

  static Future<File> _file() async {
    final directory = await getApplicationSupportDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// Returns the saved address, or null if nothing was saved yet.
  static Future<String?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final value = (await file.readAsString()).trim();
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  /// Saves the address for the next launch.
  static Future<void> save(String value) async {
    try {
      final file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(value, flush: true);
    } catch (_) {
      // Convenience only — never break the screen because saving failed.
    }
  }
}
