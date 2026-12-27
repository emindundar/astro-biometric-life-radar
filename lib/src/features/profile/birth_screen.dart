import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../core/sync.dart';
import '../../ui/toy.dart';
import '../../ui/wheel.dart';
import '../chart/chart_tiles.dart';
import '../sky/birth_sky_screen.dart';
import '../chart/cities.dart';
import '../chart/city_list.dart';
import '../chart/natal_chart.dart';
import 'backup_panel.dart';
import 'sync_panel.dart';

enum _Step { hello, date, time, city, chart }

Future<void> openBirth(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    settings: const RouteSettings(name: BirthScreen.route),
    builder: (_) => const BirthScreen(),
  ),
);

class BirthScreen extends ConsumerStatefulWidget {
  const BirthScreen({super.key});

  static const route = 'birth';

  @override
  ConsumerState<BirthScreen> createState() => _BirthScreenState();
}

class _BirthScreenState extends ConsumerState<BirthScreen> {
  late final BirthData? _saved = ref.read(appStateProvider).birth;

  late DateTime? _date = _saved?.date;
  late int? _minutes = _saved?.minutes;
  late City? _city = _saved?.city;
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

  Future<void> _bringBack(BuildContext context) async {
    if (ref.read(accountProvider) == null) return restoreBackup(context, ref);
    final google = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tekrar hoş geldin!'),
        content: const Text('Yıldızların nerede duruyor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Dosyada'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Google Drive\'da'),
          ),
        ],
      ),
    );
    if (google == null || !context.mounted) return;
    if (!google) return restoreBackup(context, ref);
    final messenger = ScaffoldMessenger.of(context);
    final connected = await ref
        .read(syncProvider.notifier)
        .connect(mayMerge: () => SyncPanel.mayMerge(context));
    if (!mounted || ref.read(appStateProvider).birth != null) return;
    final words = switch (ref.read(syncProvider)) {
      _ when connected =>
        'Drive\'ında Astro kaydı yok. Baştan başlayalım, bundan sonrası orada '
            'durur.',
      SyncState.off => null,
      SyncState.denied =>
        'İzin olmadan bakamam. Yeniden dene ve kutuyu işaretle.',
      SyncState.unreadable => 'Kaydı okuyamadım. Önce Astro\'yu güncelle.',
      _ => 'Google\'a bağlanamadım. İstersen yeniden dene.',
    };
    if (words != null) messenger.showSnackBar(SnackBar(content: Text(words)));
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
          'Doğduğun andaki gökyüzüne bakar, sana özel burç yorumunu her gün '
          'söylerim. Enerjini de sorarım, kartın ona göre gelir.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
    [
      PushButton.text('Başlayalım', onPressed: () => _go(_Step.date)),
      const Text(
        'Bilgilerin telefonunda kalır, bize gönderilmez.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15),
      ),
      if (ref.watch(syncProvider) == SyncState.working)
        Semantics(
          liveRegion: true,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Drive\'ına bakıyorum...', textAlign: TextAlign.center),
          ),
        )
      else
        TextButton(
          onPressed: () => _bringBack(context),
          child: const Text('Daha önce kullandım'),
        ),
    ],
  );

  (Widget, List<Widget>) _dateStep(BuildContext context) {
    final now = ref.read(clockProvider)();
    final date = _date;
    final tooYoung =
        date != null &&
        date.isAfter(DateTime(now.year - 16, now.month, now.day));
    return (
      WheelStep(
        says: PiloSays(
          'Ne zaman doğdun?',
          detail: tooYoung
              ? 'Astro 16 yaş ve üzeri içindir.'
              : 'Kaydırarak seç.',
        ),
        picker: CupertinoDatePicker(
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
      WheelStep(
        says: const PiloSays(
          'Saat kaçta?',
          detail: 'Bilmiyorsan yükselen burcun hesaplanmaz, gerisi çalışır.',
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

  Widget _cityStep(BuildContext context) => CityList(
    question: 'Nerede doğdun?',
    detail: 'Haritan bu şehirle çizilir. Şimdi nerede yaşadığın ayrı.',
    first: _city,
    onChosen: (city) {
      _city = city;
      _go(_Step.chart);
    },
  );

  (Widget, List<Widget>) _chartStep() => (
    Column(
      spacing: 12,
      children: [
        const PiloSays('Haritan hazır!', pose: 'high'),
        Pop(child: BirthSkyPanel(_birth)),
        ChartTiles(_birth),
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
