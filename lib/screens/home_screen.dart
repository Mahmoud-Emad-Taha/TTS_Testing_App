import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'flutter_tts_screen.dart';
import 'supertonic_screen.dart';

/// Screen 1: pick which engine to try.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          children: [
            Text(
              'TTS Compare',
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Type one sentence, then hear it from two very different '
              'speech engines.',
              style: textTheme.bodyLarge?.copyWith(
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            _EngineCard(
              icon: Icons.memory,
              color: brandColor,
              title: 'Supertonic 3',
              subtitle:
                  'A neural TTS model running on your computer. Natural voice, '
                  '10 voices and 30+ languages, served by final_api.py.',
              tags: const ['Server', 'Neural', 'Natural voice'],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupertonicScreen()),
              ),
            ),
            const SizedBox(height: 16),
            _EngineCard(
              icon: Icons.phone_android,
              color: deviceColor,
              title: 'Flutter TTS',
              subtitle:
                  'The speech engine built into this phone. Free, instant and '
                  'offline, but the voice depends on the device.',
              tags: const ['On device', 'Offline', 'Instant'],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FlutterTtsScreen()),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Supertonic needs final_api.py running on port 8025. '
                      'Flutter TTS works even when the server is off, so you '
                      'can compare the two sounds side by side.',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EngineCard extends StatelessWidget {
  const _EngineCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16, color: color),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
