import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/speech.dart';
import '../../theme/sky.dart';
import '../rules/sentence.dart';
import '../state.dart';
import '../store.dart';
import 'money_form.dart';

/// Listens to a sentence or takes a written one, then shows what was understood. Nothing is saved before that was checked.
Future<void> speak(BuildContext context) async {
  final ref = ProviderScope.containerOf(context, listen: false), root = lasting(context);
  for (;;) {
    if (!root.mounted) return;
    final sentence = await openPanel<String>(root, const SayPanel());
    if (sentence == null || !root.mounted) return;
    final book = ref.read(bookProvider).value ?? const Book();
    final draft = understand(sentence, now: ref.read(nowSource)(), categories: book.categories, known: book.known);
    if (await openPanel<bool>(root, MoneyForm.check(draft, sentence)) != true) return;
  }
}

class SayPanel extends ConsumerStatefulWidget {
  const SayPanel({super.key});
  @override
  ConsumerState<SayPanel> createState() => _SayPanelState();
}

class _SayPanelState extends ConsumerState<SayPanel> {
  late final SpeechDevice device = ref.read(platformProvider).speech;
  final _written = TextEditingController();
  StreamSubscription<Heard>? _ear;
  String said = '';
  double level = 0;
  SpeechTrouble? trouble;
  bool asked = false, _closed = false;

  @override
  void initState() {
    super.initState();
    if (device.available) _listen();
  }

  @override
  void dispose() {
    _ear?.cancel();
    _written.dispose();
    super.dispose();
  }

  void _listen() {
    _ear?.cancel();
    said = '';
    trouble = null;
    level = 0;
    _ear = device.listen().listen(_hear, onError: (_) => _hear(const Trouble(SpeechTrouble.other)), onDone: () => _stop());
  }

  void _stop() {
    _ear?.cancel();
    if (mounted) setState(() => _ear = null);
  }

  void _hear(Heard what) {
    if (!mounted) return;
    switch (what) {
      case Loudness(level: final now):
        setState(() => level = now);
      case Words(:final text, :final done):
        setState(() => said = text);
        if (!done) return;
        _stop();
        text.trim().isEmpty ? _hear(const Trouble(SpeechTrouble.nothingHeard)) : _use(text);
      case Trouble(:final why):
        setState(() => trouble = why);
        _stop();
    }
  }

  void _use(String sentence) {
    if (_closed || sentence.trim().isEmpty) return;
    _closed = true;
    Navigator.pop(context, sentence.trim());
  }

  Future<void> _fetch() async {
    final ok = await device.fetchPackage();
    if (!mounted) return;
    setState(() => asked = ok);
    if (!ok) {
      say(context, 'This tablet does not offer it here. Look in its settings under languages, for offline speech in English (India).');
    }
  }

  String get _state => switch (trouble) {
    null when _ear != null => said.isEmpty ? 'Listening' : said,
    null => said.isEmpty ? 'Press to speak' : said,
    SpeechTrouble.nothingHeard => 'Nothing was heard. Press to try again.',
    SpeechTrouble.notAllowed => 'Dear Day may not use the microphone. Allow it in the settings of the device, under apps.',
    SpeechTrouble.noPackage =>
      asked
          ? 'The tablet is getting it now. This can take a few minutes. Then press to speak.'
          : 'The tablet still needs its package to understand English (India) without internet.',
    SpeechTrouble.other => 'That did not work. Press to try again, or write it below.',
  };

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme;
    return Panel(
      title: device.available ? 'Say what you spent' : 'Write what you spent',
      action: 'Check it',
      onAction: _written.text.trim().isEmpty ? null : () => _use(_written.text),
      children: [
        if (device.available) ...[
          Center(
            child: _Sun(sky: s, on: _ear != null, level: level, onTap: () => _ear == null ? setState(_listen) : _stop()),
          ),
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                _state,
                textAlign: TextAlign.center,
                style: anek(24, weight: 650, color: s.ink, height: 1.25),
              ),
            ),
          ),
          if (trouble == SpeechTrouble.noPackage && !asked)
            Center(
              child: FilledButton.icon(
                key: const ValueKey('get-speech'),
                onPressed: _fetch,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Get it'),
              ),
            ),
          const FieldLabel('Or write it'),
        ],
        Named(
          'What you spent, in a sentence',
          child: TextField(
            stylusHandwritingEnabled: false, // PenWriting does this
            key: const ValueKey('sentence'),
            controller: _written,
            autofocus: !device.available,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
            style: anek(21, weight: 600, color: s.ink, height: 1.3),
            decoration: const InputDecoration(hint: Hint('250 for lunch by debit card', lines: 3)),
            onChanged: (_) => setState(() {
              // Someone who writes is not speaking.
              if (_ear != null) {
                _ear?.cancel();
                _ear = null;
              }
            }),
            onSubmitted: _use,
          ),
        ),
        const SizedBox(height: 18),
        if (!device.available) ...[
          Text(
            'This device cannot turn speech into text without internet, so Dear Day does not listen here.',
            style: anek(17, weight: 600, color: s.ink, height: 1.35),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          '${device.available ? 'Say' : 'Write'} how much, what for, when, and whether it was debit or credit card:\n'
          '“1,250 for shoes yesterday evening by credit card”\n'
          '“Received 4,500 for freelance work”\n'
          '“Took out 2,000 from the ATM”',
          style: text.bodyMedium!.copyWith(height: 1.5),
        ),
      ],
    );
  }
}

/// The sun listens. Its rings follow the voice.
class _Sun extends StatelessWidget {
  const _Sun({required this.sky, required this.on, required this.level, required this.onTap});
  final Sky sky;
  final bool on;
  final double level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    Widget ring(double size, double grows, Color colour) => AnimatedContainer(
      duration: Duration(milliseconds: still ? 0 : 90),
      width: size + (on && !still ? grows * level : 0),
      height: size + (on && !still ? grows * level : 0),
      decoration: BoxDecoration(shape: BoxShape.circle, color: colour),
    );
    return SizedBox(
      width: 220,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (on) ...[ring(132, 52, sky.rings[0].withValues(alpha: .35)), ring(116, 32, sky.rings[1].withValues(alpha: .6))],
          Material(
            color: on ? sky.gold : sky.action,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Press(
              key: const ValueKey('listen'),
              onTap: onTap,
              child: SizedBox.square(
                dimension: 100,
                child: Icon(
                  on ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 46,
                  color: on ? sky.goldInk : sky.actionInk,
                  semanticLabel: on ? 'Stop listening' : 'Speak',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
