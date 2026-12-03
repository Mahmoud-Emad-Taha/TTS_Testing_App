import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Common Android / iOS TTS locales, Arabic first.
const Map<String, String> _ttsLanguages = {
  'ar-SA': 'Arabic (Saudi Arabia)',
  'ar-EG': 'Arabic (Egypt)',
  'en-US': 'English (United States)',
  'en-GB': 'English (United Kingdom)',
  'fr-FR': 'French',
  'de-DE': 'German',
  'es-ES': 'Spanish',
  'it-IT': 'Italian',
  'pt-BR': 'Portuguese (Brazil)',
  'tr-TR': 'Turkish',
  'ru-RU': 'Russian',
  'hi-IN': 'Hindi',
  'ja-JP': 'Japanese',
  'ko-KR': 'Korean',
  'zh-CN': 'Chinese (Mandarin)',
};

/// Screen 3: the phone's own TTS engine through flutter_tts.
class FlutterTtsScreen extends StatefulWidget {
  const FlutterTtsScreen({super.key});

  @override
  State<FlutterTtsScreen> createState() => _FlutterTtsScreenState();
}

class _FlutterTtsScreenState extends State<FlutterTtsScreen> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _textController = TextEditingController(
    text: 'مرحبا بك، هذا اختبار للصوت.',
  );

  String _lang = 'ar-SA';
  double _rate = 0.5;
  double _pitch = 1.0;

  bool _speaking = false;
  bool _checking = true;
  bool? _arabicInstalled;
  int _installedCount = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setupTts();
  }

  @override
  void dispose() {
    _tts.stop();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _setupTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(_lang);
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);

      _tts.setStartHandler(() {
        if (mounted) setState(() => _speaking = true);
      });
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            _speaking = false;
            _error = 'TTS engine error: $message';
          });
        }
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not start the TTS engine: $error');
      }
    }

    await _checkArabic();
  }

  /// Reads the locales installed on this device and checks for Arabic.
  Future<void> _checkArabic() async {
    if (!mounted) return;
    setState(() => _checking = true);

    try {
      final rawLanguages = await _tts.getLanguages;
      final installed = <String>[];
      if (rawLanguages is List) {
        for (final language in rawLanguages) {
          installed.add(language.toString().toLowerCase());
        }
      }

      var arabic = installed.any((language) => language.startsWith('ar'));
      if (!arabic) {
        final available = await _tts.isLanguageAvailable('ar');
        arabic = available == true;
      }

      if (!mounted) return;
      setState(() {
        _installedCount = installed.length;
        _arabicInstalled = arabic;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _arabicInstalled = false;
        _checking = false;
      });
    }
  }

  Future<void> _speak() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Write some text first.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    try {
      await _tts.stop();
      await _tts.setLanguage(_lang);
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(_pitch);
      await _tts.speak(text);
    } catch (error) {
      if (mounted) {
        setState(() {
          _speaking = false;
          _error = 'Could not speak: $error';
        });
      }
    }
  }

  Future<void> _stop() async {
    await _tts.stop();
    if (mounted) setState(() => _speaking = false);
  }

  Future<void> _openTtsSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await AndroidIntent(
        action: 'com.android.settings.TTS_SETTINGS',
      ).launch();
    } catch (_) {
      try {
        await AndroidIntent(action: 'android.settings.SETTINGS').launch();
      } catch (_) {
        _showMessage('Could not open the settings screen.');
      }
    }
  }

  Future<void> _openPlayStore() async {
    if (!Platform.isAndroid) return;
    try {
      await AndroidIntent(
        action: 'android.intent.action.VIEW',
        data:
            'https://play.google.com/store/apps/details?id=com.google.android.tts',
      ).launch();
    } catch (_) {
      _showMessage('Could not open the Play Store.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showInstallHelp() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Install an Arabic voice'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Android does not always ship Arabic speech data. '
                  'To add it:',
                ),
                SizedBox(height: 12),
                Text('1. Open the Text-to-speech settings.'),
                Text('2. Pick "Google Speech Services" as the engine.'),
                Text('3. Tap "Install voice data".'),
                Text('4. Choose Arabic and install it.'),
                SizedBox(height: 12),
                Text('Then come back here and tap "Check again".'),
              ],
            ),
          ),
          actions: [
            if (Platform.isAndroid)
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _openTtsSettings();
                },
                child: const Text('Open TTS settings'),
              ),
            if (Platform.isAndroid)
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _openPlayStore();
                },
                child: const Text('Google TTS app'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter TTS')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              const Icon(Icons.phone_android, size: 18, color: deviceColor),
              const SizedBox(width: 8),
              Text(
                'The voice engine built into this device',
                style: textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ArabicBanner(
            checking: _checking,
            installed: _arabicInstalled,
            installedCount: _installedCount,
            onInstall: _showInstallHelp,
            onCheckAgain: _checkArabic,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _textController,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Text',
              hintText: 'Write what you want to hear…',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownMenu<String>(
            initialSelection: _lang,
            expandedInsets: EdgeInsets.zero,
            label: const Text('Language'),
            dropdownMenuEntries: _ttsLanguages.entries
                .map(
                  (entry) => DropdownMenuEntry(
                    value: entry.key,
                    label: '${entry.value} (${entry.key})',
                  ),
                )
                .toList(),
            onSelected: (value) {
              if (value != null) setState(() => _lang = value);
            },
          ),
          const SizedBox(height: 20),
          _SliderRow(
            label: 'Speed',
            value: _rate,
            min: 0.2,
            max: 1.0,
            onChanged: (value) => setState(() => _rate = value),
            onChangedEnd: (value) => _tts.setSpeechRate(value),
          ),
          _SliderRow(
            label: 'Pitch',
            value: _pitch,
            min: 0.5,
            max: 1.5,
            onChanged: (value) => setState(() => _pitch = value),
            onChangedEnd: (value) => _tts.setPitch(value),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _speak,
                  icon: const Icon(Icons.volume_up),
                  label: Text(_speaking ? 'Speak again' : 'Speak'),
                  style: FilledButton.styleFrom(
                    backgroundColor: deviceColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _speaking ? _stop : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 18,
                  ),
                ),
                child: const Icon(Icons.stop),
              ),
            ],
          ),
          if (_speaking)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Speaking…',
                    style: textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                ],
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEF9A9A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Color(0xFFC62828),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFFB71C1C),
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'This screen needs no server and no internet. The voice is '
            'whatever Android or iOS has installed, so it may sound robotic, '
            'especially for Arabic.',
            style: textTheme.bodySmall?.copyWith(
              color: Colors.black45,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArabicBanner extends StatelessWidget {
  const _ArabicBanner({
    required this.checking,
    required this.installed,
    required this.installedCount,
    required this.onInstall,
    required this.onCheckAgain,
  });

  final bool checking;
  final bool? installed;
  final int installedCount;
  final VoidCallback onInstall;
  final VoidCallback onCheckAgain;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (checking) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              'Checking the voices on this device…',
              style: textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
          ],
        ),
      );
    }

    final ready = installed == true;
    final color = ready ? const Color(0xFF2E7D32) : const Color(0xFFEF6C00);
    final background = ready
        ? const Color(0xFFE8F5E9)
        : const Color(0xFFFFF3E0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ready ? Icons.check_circle : Icons.warning_amber_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ready
                      ? 'Arabic voice is installed on this device.'
                      : 'Arabic voice data was not found on this device.',
                  style: textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (!ready) ...[
            const SizedBox(height: 6),
            Text(
              'Android can still speak, but Arabic may sound wrong or use an '
              'English voice. Install the Arabic voice data to fix it.',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton(
                  onPressed: onInstall,
                  style: TextButton.styleFrom(
                    foregroundColor: color,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('How to install'),
                ),
                TextButton(
                  onPressed: onCheckAgain,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Check again'),
                ),
              ],
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 30),
              child: Text(
                '$installedCount language(s) installed on this device.',
                style: textTheme.bodySmall?.copyWith(color: Colors.black45),
              ),
            ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onChangedEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangedEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            label: value.toStringAsFixed(2),
            onChanged: onChanged,
            onChangeEnd: onChangedEnd,
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            value.toStringAsFixed(2),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12, color: Colors.black45),
          ),
        ),
      ],
    );
  }
}
