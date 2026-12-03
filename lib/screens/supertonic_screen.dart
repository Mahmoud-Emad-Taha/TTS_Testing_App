import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../services/server_settings.dart';
import '../services/supertonic_api.dart';
import '../theme.dart';

const List<String> _voices = [
  'F1',
  'F2',
  'F3',
  'F4',
  'F5',
  'M1',
  'M2',
  'M3',
  'M4',
  'M5',
];

/// Language code -> name. Arabic first because that is the main use here.
const Map<String, String> _languages = {
  'ar': 'Arabic',
  'en': 'English',
  'fr': 'French',
  'de': 'German',
  'es': 'Spanish',
  'it': 'Italian',
  'pt': 'Portuguese',
  'tr': 'Turkish',
  'ru': 'Russian',
  'hi': 'Hindi',
  'ja': 'Japanese',
  'ko': 'Korean',
  'nl': 'Dutch',
  'pl': 'Polish',
  'sv': 'Swedish',
  'uk': 'Ukrainian',
  'vi': 'Vietnamese',
  'id': 'Indonesian',
  'cs': 'Czech',
  'da': 'Danish',
  'fi': 'Finnish',
  'el': 'Greek',
  'hu': 'Hungarian',
  'ro': 'Romanian',
  'sk': 'Slovak',
  'sl': 'Slovenian',
  'bg': 'Bulgarian',
  'hr': 'Croatian',
  'et': 'Estonian',
  'lt': 'Lithuanian',
  'lv': 'Latvian',
};

/// Screen 2: Supertonic 3 through the local API.
class SupertonicScreen extends StatefulWidget {
  const SupertonicScreen({super.key});

  @override
  State<SupertonicScreen> createState() => _SupertonicScreenState();
}

class _SupertonicScreenState extends State<SupertonicScreen> {
  final TextEditingController _textController = TextEditingController(
    text: 'مرحبا بك، هذا اختبار للصوت.',
  );
  final TextEditingController _serverController = TextEditingController(
    text: SupertonicApi.defaultHost,
  );
  final AudioPlayer _player = AudioPlayer();

  String _voice = 'F2';
  String _lang = 'ar';
  bool _busy = false;
  String? _error;
  SupertonicAudio? _audio;

  @override
  void initState() {
    super.initState();
    _loadServerAddress();
  }

  Future<void> _loadServerAddress() async {
    final saved = await ServerSettings.load();
    if (!mounted || saved == null) return;
    // Do not overwrite something the user already started typing.
    if (_serverController.text != SupertonicApi.defaultHost) return;
    _serverController.text = saved;
  }

  /// Cleans the typed address and remembers it for the next launch.
  String _savedBaseUrl() {
    final baseUrl = SupertonicApi.normalizeBaseUrl(_serverController.text);
    _serverController.text = baseUrl;
    unawaited(ServerSettings.save(baseUrl));
    return baseUrl;
  }

  @override
  void dispose() {
    _textController.dispose();
    _serverController.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Write some text first.');
      return;
    }

    FocusScope.of(context).unfocus();
    final baseUrl = _savedBaseUrl();
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final audio = await SupertonicApi.generate(
        baseUrl: baseUrl,
        text: text,
        voice: _voice,
        lang: _lang,
      );

      await _player.stop();
      await _player.setFilePath(audio.file.path);

      if (!mounted) return;
      setState(() {
        _audio = audio;
        _busy = false;
      });
      await _player.play();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Supertonic 3')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              const Icon(Icons.memory, size: 18, color: brandColor),
              const SizedBox(width: 8),
              Text(
                'Neural voice from your local API',
                style: textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _serverController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Server address',
              hintText: '127.0.0.1:8025',
              prefixIcon: Icon(Icons.dns_outlined),
              border: OutlineInputBorder(),
              helperText:
                  'Emulator: keep 127.0.0.1:8025 and run '
                  'adb reverse tcp:8025 tcp:8025.\n'
                  'Real phone: your computer IP, e.g. 192.168.1.3:8025',
              helperMaxLines: 3,
            ),
            onSubmitted: (_) => _savedBaseUrl(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            minLines: 4,
            maxLines: 8,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'Text',
              hintText: 'Write what you want to hear…',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownMenu<String>(
                  initialSelection: _voice,
                  expandedInsets: EdgeInsets.zero,
                  label: const Text('Voice'),
                  dropdownMenuEntries: _voices
                      .map(
                        (voice) => DropdownMenuEntry(
                          value: voice,
                          label:
                              '$voice  (${voice.startsWith('F') ? 'female' : 'male'})',
                        ),
                      )
                      .toList(),
                  onSelected: (value) {
                    if (value != null) setState(() => _voice = value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownMenu<String>(
                  initialSelection: _lang,
                  expandedInsets: EdgeInsets.zero,
                  label: const Text('Language'),
                  dropdownMenuEntries: _languages.entries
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
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _generate,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.graphic_eq),
            label: Text(_busy ? 'Generating…' : 'Generate & play'),
            style: FilledButton.styleFrom(
              backgroundColor: brandColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          if (_busy)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'The model is working on the server. A few seconds is normal.',
                style: textTheme.bodySmall?.copyWith(color: Colors.black45),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _ErrorBox(message: _error!),
          ],
          if (_audio != null) ...[
            const SizedBox(height: 20),
            _ResultCard(audio: _audio!, player: _player),
          ],
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.audio, required this.player});

  final SupertonicAudio audio;
  final AudioPlayer player;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brandColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Audio ready',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(audio.elapsed.inMilliseconds / 1000).toStringAsFixed(1)} s',
                style: textTheme.bodySmall?.copyWith(color: Colors.black45),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<PlayerState>(
            stream: player.playerStateStream,
            builder: (context, snapshot) {
              final state = snapshot.data;
              final playing = state?.playing ?? false;
              final processing =
                  state?.processingState ?? ProcessingState.idle;
              final loading =
                  processing == ProcessingState.loading ||
                  processing == ProcessingState.buffering;

              return Row(
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: brandColor),
                    onPressed: loading
                        ? null
                        : () {
                            if (playing) {
                              player.pause();
                            } else {
                              player.play();
                            }
                          },
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: () => player.stop(),
                    icon: const Icon(Icons.stop),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loading ? 'Loading…' : 'Tap play to hear it again',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${(audio.bytes / 1024).toStringAsFixed(0)} KB · '
                          'id ${audio.id.substring(0, 8)}…',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.black38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF9A9A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFC62828), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB71C1C),
                height: 1.4,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
