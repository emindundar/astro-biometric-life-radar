import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/reminder.dart';
import '../../ui/toy.dart';
import '../profile/reminder_panel.dart' show bellBlocked;
import '../sky/sky_now.dart';
import 'letter.dart';
import 'mail_flight.dart';

const openings = [
  'Bugün beni güldüren şey: ',
  'Şu an en çok istediğim şey: ',
  'Unutmak istemediğim an: ',
];

const _longest = 2000;

String daysLeft(DateTime now, Letter letter) {
  final opens = DateTime.parse(letter.opens);
  final days = DateTime.utc(
    opens.year,
    opens.month,
    opens.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return days == 1 ? 'Yarın dönüyor.' : '$days gün sonra dönüyor.';
}

enum _Step { write, away, arrived, letter, kept }

class MailScreen extends ConsumerStatefulWidget {
  const MailScreen({super.key});

  static const route = 'mail';

  @override
  ConsumerState<MailScreen> createState() => _MailScreenState();
}

class _MailScreenState extends ConsumerState<MailScreen> {
  late DateTime _now = ref.read(clockProvider)();
  late final _lifecycle = AppLifecycleListener(
    onResume: () => setState(() => _now = ref.read(clockProvider)()),
  );
  late final _text = TextEditingController(
    text: ref.read(lettersProvider.notifier).draft,
  );
  final _field = FocusNode();
  late _Step _step = _first();
  Letter? _letter;
  Letter? _sent;
  bool _sending = false;
  bool _fromKept = false;
  Timer? _landing;

  _Step _first() {
    final letters = ref.read(lettersProvider);
    if (letters.arrived(_now) != null) return _Step.arrived;
    return letters.away(_now) != null ? _Step.away : _Step.write;
  }

  @override
  void initState() {
    super.initState();
    _text;
    _lifecycle;
  }

  @override
  void dispose() {
    _landing?.cancel();
    _lifecycle.dispose();
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (_step == _Step.away && step != _Step.away) _sent = null;
      _step = step;
    });
  }

  void _type(String text) {
    ref.read(lettersProvider.notifier).keepDraft(text);
    setState(() {});
  }

  void _begin(String opening) {
    _text.value = TextEditingValue(
      text: opening,
      selection: TextSelection.collapsed(offset: opening.length),
    );
    _type(opening);
    _field.requestFocus();
  }

  Future<void> _send() async {
    if (_sending || _step != _Step.write) return;
    _sending = true;
    final Letter sent;
    try {
      sent = await ref
          .read(lettersProvider.notifier)
          .send(_text.text.trim(), ref.read(clockProvider)());
    } finally {
      _sending = false;
    }
    if (!mounted) return;
    _text.clear();
    _sent = sent;
    _landing = Timer(const Duration(milliseconds: 600), () {});
    _go(_Step.away);
  }

  Future<void> _open(Letter letter) async {
    HapticFeedback.mediumImpact();
    _fromKept = false;
    _letter = letter;
    _go(_Step.letter);
    final opened = await ref.read(lettersProvider.notifier).open(letter);
    if (mounted) setState(() => _letter = opened);
  }

  Future<void> _remove(Letter letter) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mektup silinsin mi?'),
        content: const Text('Geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    _sent = null;
    await ref.read(lettersProvider.notifier).remove(letter);
    if (!mounted) return;
    _go(_first());
  }

  void _back() => switch (_step) {
    _Step.kept => _go(_first()),
    _Step.letter when _fromKept => _go(_Step.kept),
    _ => Navigator.pop(context),
  };

  String _date(String day) =>
      MaterialLocalizations.of(context).formatFullDate(DateTime.parse(day));

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(lettersProvider);
    final gone = switch (_step) {
      _Step.away => _sent == null && letters.away(_now) == null,
      _Step.arrived => letters.arrived(_now) == null,
      _ => false,
    };
    if (gone) _step = _first();
    final (body, actions) = switch (_step) {
      _Step.write => _write(letters.kept.length),
      _Step.away => _away(letters),
      _Step.arrived => _arrived(letters),
      _Step.letter => _read(_letter!, letters),
      _Step.kept => _kept(letters.kept),
    };
    return StepScreen(
      step: _step,
      title: 'Ay\'a mektup',
      onBack: _back,
      body: body,
      actions: actions,
    );
  }

  Widget _keptLink(int count) => TextButton(
    onPressed: () => _go(_Step.kept),
    child: Text('Eski mektupların ($count)'),
  );

  (Widget, List<Widget>) _write(int kept) {
    final words = _text.text.trim();
    final room = _longest - _text.text.characters.length;
    final ready =
        words.isNotEmpty && !openings.any((opening) => opening.trim() == words);
    return (
      Column(
        spacing: 16,
        children: [
          PiloSays(
            'Kendine bir mektup yaz',
            detail:
                'Ay\'a götüreyim. Dolunayda geri gelir: '
                '${_date(dayKey(returnNight(_now)))}.',
            pose: 'give',
          ),
          Semantics(
            label: 'Mektubun',
            child: TextField(
              controller: _text,
              focusNode: _field,
              minLines: 5,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(_longest)],
              decoration: const InputDecoration(hintText: 'Sevgili ben...'),
              onChanged: _type,
            ),
          ),
          if (room <= 100)
            Text(
              room <= 0
                  ? 'Mektubun doldu, daha uzunu sığmıyor.'
                  : '$room harflik yer kaldı.',
            ),
          if (_text.text.isEmpty)
            Column(
              children: [
                for (final opening in openings)
                  TextButton(
                    onPressed: () => _begin(opening),
                    child: Text(
                      '${opening.trim().replaceAll(':', '')}...',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          if (kept > 0) _keptLink(kept),
        ],
      ),
      [
        PushButton.text(
          ready ? 'Ay\'a gönder' : 'Bir şeyler yaz',
          onPressed: ready ? _send : null,
        ),
        const Text(
          'Mektubunu biz görmeyiz.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15),
        ),
      ],
    );
  }

  Widget _flight(Trip trip, {VoidCallback? onTap}) {
    final sky = SkyNow(_now, ref.read(appStateProvider).birth!.city);
    return MailFlight(
      trip: trip,
      lit: sky.moonLit,
      litOnRight: sky.moonGrows,
      height: min(MediaQuery.sizeOf(context).height * 0.42, 380),
      onTap: onTap,
    );
  }

  Widget _words(String title, String detail) => Column(
    spacing: 8,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
          textScaler: headingScaler(context),
        ),
      ),
      Text(detail, textAlign: TextAlign.center),
    ],
  );

  Future<void> _ringForMail() async {
    final messenger = ScaffoldMessenger.of(context);
    final allowed = await ref.read(reminderProvider.notifier).ringForMail();
    if (!mounted) return;
    ref.invalidate(mayRingProvider);
    setState(() {});
    if (!allowed) {
      messenger.showSnackBar(const SnackBar(content: Text(bellBlocked)));
    }
  }

  (Widget, List<Widget>) _away(List<Letter> letters) {
    final letter = _sent ?? letters.away(_now)!;
    final kept = letters.kept.length;
    ref.watch(reminderProvider);
    final rings =
        ref.read(reminderProvider.notifier).ringsForMail &&
        ref.watch(mayRingProvider).value == true;
    return (
      Column(
        spacing: 16,
        children: [
          _flight(_sent != null ? Trip.going : Trip.there),
          _words(
            _sent != null ? 'Mektubun yolda!' : 'Mektubun Ay\'da',
            'Dolunayda geri gelir: ${_date(letter.opens)}.'
            '${rings ? ' O gün sana haber veririm.' : ''}',
          ),
          if (kept > 0) _keptLink(kept),
        ],
      ),
      [
        if (!rings)
          PushButton.text('Dönünce haber ver', onPressed: () => _ringForMail()),
        PushButton.text(
          'Tamam',
          second: !rings,
          onPressed: () {
            if (_landing?.isActive ?? false) return;
            Navigator.pop(context);
          },
        ),
        TextButton(
          onPressed: () => _remove(letter),
          child: const Text('Mektubu sil'),
        ),
      ],
    );
  }

  (Widget, List<Widget>) _arrived(List<Letter> letters) {
    final letter = letters.arrived(_now)!;
    return (
      Column(
        spacing: 16,
        children: [
          _flight(Trip.back, onTap: () => _open(letter)),
          _words(
            'Ay\'dan mektubun var!',
            'Bunu kendine yazmıştın: ${_date(letter.written)}.',
          ),
        ],
      ),
      [PushButton.text('Mektubu aç', onPressed: () => _open(letter))],
    );
  }

  (Widget, List<Widget>) _read(Letter letter, List<Letter> letters) {
    final next = _first();
    return (
      Column(
        spacing: 16,
        children: [
          const Pop(child: Art('h03', size: 130)),
          Pop(
            order: 1,
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    _date(letter.written),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(letter.text, style: const TextStyle(fontSize: 19)),
                ],
              ),
            ),
          ),
        ],
      ),
      [
        PushButton.text(switch (next) {
          _Step.arrived => 'Sıradaki mektup',
          _Step.away => 'Tamam',
          _ => 'Yeni mektup yaz',
        }, onPressed: () => _go(next)),
        TextButton(
          onPressed: () => _remove(letter),
          child: const Text('Mektubu sil'),
        ),
      ],
    );
  }

  (Widget, List<Widget>) _kept(List<Letter> kept) => (
    Column(
      spacing: 12,
      children: [
        const PiloSays('Eski mektupların', pose: 'hello'),
        for (final letter in kept)
          PushButton.text(
            _date(letter.written),
            second: true,
            onPressed: () {
              _letter = letter;
              _fromKept = true;
              _go(_Step.letter);
            },
          ),
      ],
    ),
    const [],
  );
}
