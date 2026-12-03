import 'package:flutter_test/flutter_test.dart';
import 'package:tts_final_project/main.dart';

void main() {
  testWidgets('home screen shows both engines', (tester) async {
    await tester.pumpWidget(const TtsCompareApp());

    expect(find.text('TTS Compare'), findsOneWidget);
    expect(find.text('Supertonic 3'), findsOneWidget);
    expect(find.text('Flutter TTS'), findsOneWidget);
  });
}
