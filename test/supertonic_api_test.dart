import 'package:flutter_test/flutter_test.dart';
import 'package:tts_final_project/services/supertonic_api.dart';

void main() {
  group('normalizeBaseUrl', () {
    test('keeps a full http address without a trailing slash', () {
      expect(
        SupertonicApi.normalizeBaseUrl('http://192.168.1.3:8025/'),
        'http://192.168.1.3:8025',
      );
    });

    test('adds http:// and the default port', () {
      expect(
        SupertonicApi.normalizeBaseUrl('192.168.1.3'),
        'http://192.168.1.3:8025',
      );
    });

    test('accepts host:port as typed', () {
      expect(
        SupertonicApi.normalizeBaseUrl(' 192.168.1.3:8025 '),
        'http://192.168.1.3:8025',
      );
    });

    test('falls back to the emulator default when empty', () {
      expect(SupertonicApi.normalizeBaseUrl('   '), SupertonicApi.defaultBaseUrl);
    });
  });
}
