import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/confetti.dart';
import '../../ui/toy.dart';
import '../../ui/wheel.dart';
import '../daily/content.dart';
import '../sky/share_card.dart';
import 'people.dart';
import 'two.dart';
import 'two_card.dart';
import 'two_panel.dart';

enum _Step { all, name, date, time, two }

/// The user and someone close, chart next to chart.
class TwoScreen extends ConsumerStatefulWidget {
  const TwoScreen({super.key, this.person});

  /// Whom to show first; null to add someone.
  final Person? person;

  static const route = 'two';

  @override
  ConsumerState<TwoScreen> createState() => _TwoScreenState();
}

class _TwoScreenState extends ConsumerState<TwoScreen> {
  late Person? _person = widget.person;
  late _Step _step = _person == null ? _Step.name : _Step.two;
  final _name = TextEditingController();

  /// Null until the wheel is turned: a default is not an answer.
  DateTime? _born;
  int? _minutes;
  bool _sharing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _back() {
    final isNew = _person == null;
    switch (_step) {
      case _Step.date:
        _go(_Step.name);
      case _Step.time:
        _go(isNew ? _Step.date : _Step.two);
      case _Step.name when ref.read(peopleProvider).isNotEmpty:
        _go(_Step.all);
      case _Step.two when ref.read(peopleProvider).length > 1:
        _go(_Step.all);
      case _:
        Navigator.pop(context);
    }
  }

  void _add() {
    _name.clear();
    _person = _born = _minutes = null;
    _go(_Step.name);
  }

  /// The time is asked only where it changes the answer.
  void _dated() {
    final signs = Signs.of(Person('', _born!));
    signs.sun == null || signs.moon == null ? _go(_Step.time) : _save();
  }

  void _save() {
    final old = _person;
    final person = Person(
      old?.name ?? _name.text.trim(),
      old?.born ?? _born!,
      minutes: _minutes,
    );
    ref.read(peopleProvider.notifier).save(person, old: old);
    HapticFeedback.mediumImpact();
    _person = person;
    _go(_Step.two);
  }

  Future<void> _remove(Person person) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${person.name} silinsin mi?'),
        content: const Text('Adı ve doğum günü bu telefondan silinir.'),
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
    ref.read(peopleProvider.notifier).remove(person);
    if (ref.read(peopleProvider).isEmpty) {
      Navigator.pop(context);
    } else {
      _person = null;
      _go(_Step.all);
    }
  }

  Future<void> _share(Two two) async {
    final box = context.findRenderObject()! as RenderBox;
    final from = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final picture = await drawTwoCard(two);
      if (!mounted) return;
      await ref.read(shareProvider)(picture, from);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Paylaşılamadı. Yeniden dene.')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final birth = ref.watch(appStateProvider).birth;
    if (birth == null) return const SizedBox.shrink(); // everything deleted
    final (body, actions) = switch (_step) {
      _Step.all => _all(),
      _Step.name => _nameStep(),
      _Step.date => _dateStep(),
      _Step.time => _timeStep(),
      _Step.two => _two(Two(birth, _person!)),
    };
    return StepScreen(
      step: _step,
      title: 'İkiniz',
      onBack: _back,
      body: body,
      actions: actions,
    );
  }

  (Widget, List<Widget>) _all() => (
    Column(
      spacing: 12,
      children: [
        const PiloSays('Kiminle bakalım?', pose: 'hello'),
        for (final person in ref.watch(peopleProvider))
          PushButton(
            second: true,
            onPressed: () {
              _person = person;
              _go(_Step.two);
            },
            child: Text(person.name),
          ),
      ],
    ),
    [PushButton.text('Birini ekle', onPressed: _add)],
  );

  (Widget, List<Widget>) _nameStep() {
    final ready = _name.text.trim().isNotEmpty;
    return (
      Column(
        spacing: 20,
        children: [
          const PiloSays(
            'Kimi seviyorsun?',
            detail: 'Annen, arkadaşın, eşin... Adını yaz.',
          ),
          Semantics(
            label: 'Adı',
            child: TextField(
              controller: _name,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              decoration: const InputDecoration(hintText: 'Örn. Annem'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => ready ? _go(_Step.date) : null,
            ),
          ),
        ],
      ),
      [
        PushButton.text(
          ready ? 'Devam' : 'Adını yaz',
          onPressed: ready ? () => _go(_Step.date) : null,
        ),
        const Text(
          'Adı ve doğum günü telefonunda kalır.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15),
        ),
      ],
    );
  }

  (Widget, List<Widget>) _dateStep() {
    final now = ref.read(clockProvider)();
    final born = _born;
    return (
      WheelStep(
        says: PiloSays(
          '${_name.text.trim()} ne zaman doğdu?',
          detail: 'Kaydırarak seç.',
        ),
        picker: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: born ?? DateTime(1995),
          minimumDate: DateTime(1920),
          minimumYear: 1920,
          maximumDate: now,
          maximumYear: now.year,
          onDateTimeChanged: (value) =>
              setState(() => _born = DateUtils.dateOnly(value)),
        ),
      ),
      [
        PushButton.text(
          born == null
              ? 'Tarihi seç'
              : '${MaterialLocalizations.of(context).formatCompactDate(born)}, devam',
          onPressed: born == null ? null : _dated,
        ),
      ],
    );
  }

  (Widget, List<Widget>) _timeStep() {
    final minutes = _minutes;
    final wheel = minutes ?? 12 * 60;
    final signs = Signs.of(Person('', _person?.born ?? _born!));
    final (body, names) = signs.sun == null
        ? ('Güneş', signs.suns)
        : ('Ay', signs.moons);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: wheel ~/ 60, minute: wheel % 60),
      alwaysUse24HourFormat: true,
    );
    return (
      WheelStep(
        says: PiloSays(
          'Saat kaçta doğdu?',
          detail:
              'O gün $body burç değiştirdi: ${names.join(' ya da ')}. '
              'Saat bunu söyler.',
        ),
        picker: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.time,
          use24hFormat: true,
          initialDateTime: DateTime(2000, 1, 1, wheel ~/ 60, wheel % 60),
          onDateTimeChanged: (value) =>
              setState(() => _minutes = value.hour * 60 + value.minute),
        ),
      ),
      [
        PushButton.text(
          minutes == null ? 'Saati seç' : '$time, devam',
          onPressed: minutes == null ? null : _save,
        ),
        PushButton.text(
          'Saatini bilmiyorum',
          second: true,
          onPressed: () {
            _minutes = null;
            _save();
          },
        ),
      ],
    );
  }

  (Widget, List<Widget>) _two(Two two) {
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final today = ref.read(clockProvider)();
    final person = two.person;
    final title = two.title;
    final days = two.daysTogether(today);
    final round = two.nextRound(today);
    final gesture = two.gesture(today);
    return (
      Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const Center(child: Pop(child: Art('duo', size: 250))),
              Text(
                'Sen ve ${person.name}',
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              if (title != null) ...[
                Text(
                  title.name,
                  textAlign: TextAlign.center,
                  style: text.displaySmall,
                  textScaler: headingScaler(context),
                ),
                Text(title.line, textAlign: TextAlign.center),
              ],
              for (final (i, trait) in two.traits.indexed)
                Pop(order: i + 1, child: _trait(trait)),
              if (_unknown(two) case final words?)
                Panel(
                  child: Column(
                    children: [
                      Text(words, textAlign: TextAlign.center),
                      if (two.theirs.sun == null || two.theirs.moon == null)
                        TextButton(
                          onPressed: () {
                            _minutes = person.minutes;
                            _go(_Step.time);
                          },
                          child: const Text('Saatini ekle'),
                        ),
                    ],
                  ),
                ),
              Pop(
                order: 3,
                child: Panel(
                  child: Column(
                    spacing: 4,
                    children: [
                      Text(
                        '${countOf(context, days)} gün',
                        style: text.headlineSmall,
                        textScaler: headingScaler(context),
                      ),
                      const Text(
                        'Bugüne kadar aynı göğün altında bu kadar gün geçirdiniz.',
                        textAlign: TextAlign.center,
                      ),
                      if (!two.isRound(today))
                        Text(
                          '${countOf(context, round.day)}. gününüz: '
                          '${dates.formatFullDate(round.date)}',
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
              if (gesture != null)
                Pop(
                  order: 4,
                  child: Panel(
                    child: Column(
                      spacing: 4,
                      children: [
                        Text(
                          'Bugün ${person.name} için',
                          textAlign: TextAlign.center,
                          style: text.titleLarge,
                          textScaler: headingScaler(context),
                        ),
                        Text(gesture.text, textAlign: TextAlign.center),
                        Text(
                          'Konuyu Ay seçti: ${topics[gesture.house - 1]}.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              const Text(
                'Bu bir oyun: astroloji kimseyi ölçmez, notunuz yok.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: _add,
                    child: const Text('Başka birini ekle'),
                  ),
                  TextButton(
                    onPressed: () => _remove(person),
                    child: Text('${person.name} silinsin'),
                  ),
                ],
              ),
            ],
          ),
          if (two.isRound(today))
            const Positioned.fill(child: IgnorePointer(child: Confetti())),
        ],
      ),
      [
        if (title != null)
          PushButton.text(
            'Resmini paylaş',
            onPressed: _sharing ? null : () => _share(two),
          ),
      ],
    );
  }

  Widget _trait(Trait trait) => MergeSemantics(
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(trait.about, style: Theme.of(context).textTheme.titleLarge),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: energyAccents.values.elementAt(trait.alike ? 1 : 0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  trait.alike ? 'Benzer' : 'Farklı',
                  style: const TextStyle(color: ink, fontSize: 15),
                ),
              ),
            ],
          ),
          Text(trait.text),
        ],
      ),
    ),
  );

  /// Says what is missing, and never fills it in.
  String? _unknown(Two two) {
    String? tell(String whose, Signs signs) => signs.sun == null
        ? '$whose doğduğu gün Güneş burç değiştirdi: ${signs.suns.join(' ya da ')}.'
        : signs.moon == null
        ? '$whose doğduğu gün Ay burç değiştirdi: ${signs.moons.join(' ya da ')}.'
        : null;
    final words = [
      ?tell(two.person.name, two.theirs),
      ?tell('Senin', two.mine),
    ];
    if (words.isEmpty) return null;
    return [
      ...words,
      'Doğum saati olmadan hangisi olduğu bilinmez.',
      if (two.mine.sun == null || two.mine.moon == null)
        'Kendi saatini "Haritam"da ekleyebilirsin.',
    ].join(' ');
  }
}
