import 'package:material_ui/material_ui.dart';

/// Colour of the Supertonic (server) side of the app.
const Color brandColor = Color(0xFF4F46E5);

/// Colour of the Flutter TTS (device) side of the app.
const Color deviceColor = Color(0xFF0F766E);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: brandColor);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF6F5FB),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF6F5FB),
      foregroundColor: Color(0xFF1B1B2F),
      elevation: 0,
      centerTitle: false,
    ),
  );
}
