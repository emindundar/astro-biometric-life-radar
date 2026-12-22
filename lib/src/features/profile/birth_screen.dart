import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/chart_tiles.dart';
import '../chart/cities.dart';
import '../chart/natal_chart.dart';

const _bigCities = ['İstanbul', 'Ankara', 'İzmir'];

enum _Step { hello, date, time, city, chart }

/// First run of the app, and later the way to correct birth data.
class BirthScreen extends ConsumerStatefulWidget {
  const BirthScreen({super.key});

  static const route = 'birth';

  @override
  ConsumerState<BirthScreen> createState() => _BirthScreenState();
}

class _BirthScreenState extends ConsumerState<BirthScreen> {
  late final BirthData? _saved = ref.read(appStateProvider).birth;

  /// Null until the user turns the wheel: a default must never pass as an
  /// answer.
  late DateTime? _date = _saved?.date;
  late int? _minutes = _saved?.minutes;
  late City? _city = _saved?.city;
  String _query = '';
  late _Step _step = _saved == null ? _Step.hello : _Step.date;

  BirthData get _birth =>
      BirthData(date: _date!, minutes: _minutes, city: _city!);

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _back() {
    if (_saved != null && _step == _Step.date) {
      Navigator.pop(context);
    } else {
      _go(_Step.values[_step.index - 1]);
    }
  }

  Future<void> _save() async {
    await ref.read(appStateProvider.notifier).saveBirth(_birth);
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final (body, actions) = switch (_step) {
      _Step.hello => _hello(context),
      _Step.date => _dateStep(context),
      _Step.time => _timeStep(context),
      _Step.city => (_cityStep(context), const <Widget>[]),
      _Step.chart => _chartStep(),
    };
    return StepScreen(
      step: _step,
      progress: _step == _Step.hello ? null : _step.index / 4,
      onBack: _step == _Step.hello ? null : _back,
      scrolls: _step != _Step.city,
      decor: _step == _Step.hello,
      body: body,
      actions: actions,
    );
  }

  (Widget, List<Widget>) _hello(BuildContext context) => (
    Column(
      children: [
        const Pop(child: Pilo('hello', size: 340)),
        Text(
          'Merhaba, ben Pilo!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
          textScaler: headingScaler(context),
        ),
        const SizedBox(height: 8),
        const Text(
          'Her sabah enerjini seç, gününe küçük bir öğüt al. 20 saniye sürer.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
    [
      PushButton.text('Başlayalım', onPressed: () => _go(_Step.date)),
      const Text(
        'Bilgilerin telefonunda kalır, kimseye gönderilmez.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15),
      ),
    ],
  );

  (Widget, List<Widget>) _dateStep(BuildContext context) {
    final now = ref.read(clockProvider)();
    // Minimum age: see docs/design.md.
    final date = _date;
    final tooYoung =
        date != null &&
        date.isAfter(DateTime(now.year - 16, now.month, now.day));
    return (
      _wheel(
        PiloSays(
          'Ne zaman doğdun?',
          detail: tooYoung
              ? 'Astro 16 yaş ve üzeri içindir.'
              : 'Kaydırarak seç.',
        ),
        CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: date ?? DateTime(1995),
          minimumDate: DateTime(1920),
          minimumYear: 1920,
          maximumDate: now,
          maximumYear: now.year,
          onDateTimeChanged: (value) =>
              setState(() => _date = DateUtils.dateOnly(value)),
        ),
      ),
      [
        PushButton.text(
          date == null
              ? 'Tarihi seç'
              : '${MaterialLocalizations.of(context).formatCompactDate(date)}, devam',
          onPressed: date == null || tooYoung ? null : () => _go(_Step.time),
        ),
      ],
    );
  }

  (Widget, List<Widget>) _timeStep(BuildContext context) {
    final minutes = _minutes;
    final wheel = minutes ?? 12 * 60;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: wheel ~/ 60, minute: wheel % 60),
      alwaysUse24HourFormat: true,
    );
    return (
      _wheel(
        const PiloSays(
          'Saat kaçta?',
          detail: 'Bilmiyorsan yükselen burcun hesaplanmaz, gerisi çalışır.',
        ),
        CupertinoDatePicker(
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
          onPressed: minutes == null ? null : () => _go(_Step.city),
        ),
        PushButton.text(
          'Saatimi bilmiyorum',
          second: true,
          onPressed: () {
            _minutes = null;
            _go(_Step.city);
          },
        ),
      ],
    );
  }

  Widget _wheel(Widget says, Widget picker) => Column(
    spacing: 20,
    children: [
      says,
      Panel(
        child: SizedBox(
          height: 200,
          child: CupertinoTheme(
            data: CupertinoThemeData(
              brightness: Theme.of(context).brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                  color: Mood.of(context).text,
                ),
              ),
            ),
            child: picker,
          ),
        ),
      ),
    ],
  );

  Widget _cityStep(BuildContext context) {
    // Without a search, the likeliest answers come first.
    final first = _city == null
        ? _bigCities.map((name) => cities.firstWhere((c) => c.name == name))
        : [_city!];
    final found = _query.isEmpty
        ? {...first, ...cities}.toList()
        : cities.where((c) => _fold(c.name).contains(_fold(_query))).toList();
    return Column(
      children: [
        // Leaves with the keyboard, so the list keeps its room.
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          const PiloSays('Nerede doğdun?'),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _query,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            hintText: 'Şehir ara',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: found.isEmpty
              ? const Align(
                  alignment: Alignment.topCenter,
                  child: Panel(
                    child: Text(
                      'Listede yok. En yakın büyük şehri seçebilirsin.',
                    ),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.only(
                    bottom: 16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: found.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => PushButton(
                    second: true,
                    onPressed: () {
                      _city = found[i];
                      _go(_Step.chart);
                    },
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(found[i].name),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  (Widget, List<Widget>) _chartStep() => (
    Column(
      spacing: 12,
      children: [
        const PiloSays('Haritan hazır!', pose: 'high'),
        ChartTiles(NatalChart(_birth)),
      ],
    ),
    [
      PushButton.text(
        _saved == null ? 'İlk kartıma geç' : 'Kaydet',
        onPressed: _save,
      ),
    ],
  );
}

/// Lets "istanbul", "Istanbul" and "İstanbul" find the same city.
String _fold(String text) {
  const from = 'İIıŞşĞğÜüÖöÇç';
  const to = 'iiissgguuoocc';
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char.toLowerCase() : to[i]);
  }
  return buffer.toString();
}
