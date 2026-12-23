import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../chart/city_list.dart';
import 'look_up.dart';
import 'sky_now.dart';
import 'window_painter.dart';

class LookUpScreen extends ConsumerStatefulWidget {
  const LookUpScreen({super.key});

  @override
  ConsumerState<LookUpScreen> createState() => _LookUpScreenState();
}

class _LookUpScreenState extends ConsumerState<LookUpScreen> {
  static const _near = 6.0, _far = 14.0;

  final _hold = ValueNotifier(Hold.towards(180, 25));
  StreamSubscription<List<double>>? _compass;
  Timer? _clock;

  Vec? _up, _magnet;

  bool _feels = false;

  int _trust = 2;

  bool _sideways = true;
  bool _choosing = false;
  Overhead? _sky;
  String? _target;
  bool _found = false;
  String _where = '';
  bool _atSun = false;
  bool _disturbed = false;

  @override
  void initState() {
    super.initState();
    _look();

    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _look());
    _compass = ref
        .read(compassProvider)
        .listen(_feel, onError: (Object _) => setState(() => _feels = false));
  }

  @override
  void dispose() {
    _compass?.cancel();
    _clock?.cancel();
    _hold.dispose();
    super.dispose();
  }

  void _look() {
    final city = ref.read(placeProvider);
    final now = ref.read(clockProvider)();
    if (city == null || SkyNow.offsetOf(city, now) != now.timeZoneOffset) {
      setState(() => _sky = null);
      return;
    }
    final sky = Overhead(now, city);
    final opens = _sky == null;
    setState(() {
      _sky = sky;
      if (sky.visible.every((s) => s.name != _target)) {
        _target = sky.visible.firstOrNull?.name;
        _found = false;
      }
    });
    if (_sight case final sight? when opens && !_feels) {
      _hold.value = Hold.towards(sight.place.azimuth + 40, 25);
    }
    _judge();
  }

  void _feel(List<double> felt) {
    final [ux, uy, uz, mx, my, mz, trust] = felt;
    if (mx == 0 && my == 0 && mz == 0) {
      _magnet = null;
      if (_feels) setState(() => _feels = false);
      return;
    }
    Vec smooth(Vec? old, Vec now) {
      if (old == null) return now;
      double mix(double a, double b) => a + (b - a) * 0.15;
      return (x: mix(old.x, now.x), y: mix(old.y, now.y), z: mix(old.z, now.z));
    }

    _up = smooth(_up, (x: ux, y: uy, z: uz));
    final magnet = _magnet = smooth(_magnet, (x: mx, y: my, z: mz));
    final sky = _sky;
    if (sky == null) return;
    final hold = Hold.felt(_up!, magnet, sky.compassError);
    if (hold == null) return;
    final pull = sqrt(
      magnet.x * magnet.x + magnet.y * magnet.y + magnet.z * magnet.z,
    );
    final disturbed = pull < 18 || pull > 85;
    if (!_feels || disturbed != _disturbed || trust.toInt() != _trust) {
      setState(() {
        _feels = true;
        _disturbed = disturbed;
        _trust = trust.toInt();
      });
    }
    _hold.value = hold;
    _judge();
  }

  void _drag(DragUpdateDetails drag) {
    if (_feels) return;
    final scale = windowAngle / MediaQuery.sizeOf(context).height;
    final hold = _hold.value;
    final altitude = (hold.altitude + drag.delta.dy * scale).clamp(-10.0, 85.0);
    _hold.value = Hold.towards(
      hold.azimuth - drag.delta.dx * scale / max(0.2, cos(altitude * pi / 180)),
      altitude,
    );
    _judge();
  }

  Sight? get _sight =>
      _sky?.visible.where((s) => s.name == _target).firstOrNull;

  void _judge() {
    final sky = _sky;
    if (sky == null) return;
    final hold = _hold.value;
    final atSun = sky.sun.altitude > -1 && hold.offFrom(sky.sun) < 18;
    var found = _found;
    var where = '';
    if (_sight case final sight?) {
      final off = hold.offFrom(sight.place);
      final sure = !_feels || _trust > 0 && !_disturbed;
      found = sure && off < (_found ? _far : _near);
      if (!found) {
        final seen = hold.see(sight.place.azimuth, sight.place.altitude);
        final turn =
            180 - ((sight.place.azimuth - hold.azimuth) % 360 - 180).abs();
        final (x, y) = (seen.x.abs(), seen.y.abs());
        _sideways = _sideways ? x * 1.4 > y : x > y * 1.4;
        where = hold.altitude < -20
            ? 'Telefonunu yukarı kaldır.'
            : off > 70 && turn > 100 && hold.altitude < 60
            ? 'Arkanda kalıyor, dön.'
            : _sideways
            ? (seen.x > 0 ? 'Daha sağda.' : 'Daha solda.')
            : (seen.y > 0 ? 'Daha yukarıda.' : 'Daha aşağıda.');
      }
    }
    if (found && !_found) HapticFeedback.heavyImpact();
    if (found != _found || where != _where || atSun != _atSun) {
      setState(() {
        _found = found;
        _where = where;
        _atSun = atSun;
      });
    }
  }

  void _seek(String name) {
    HapticFeedback.selectionClick();
    setState(() {
      _target = name;
      _found = false;
    });
    _judge();
  }

  @override
  Widget build(BuildContext context) {
    final sky = _sky;
    if (sky == null || _choosing) {
      return StepScreen(
        step: 'place',
        scrolls: false,
        onBack: () => _choosing
            ? setState(() => _choosing = false)
            : Navigator.pop(context),
        body: CityList(
          question: 'Şu an neredesin?',
          detail: 'Gök şehirden şehre değişir.',
          first:
              cityOverhead(
                ref.read(placeProvider),
                ref.read(appStateProvider).birth?.city,
                ref.read(clockProvider)(),
              ) ??
              ref.read(appStateProvider).birth?.city,
          locates: true,
          onChosen: (city) {
            if (cityOverhead(city, null, ref.read(clockProvider)()) == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Telefonunun saati bu şehrin saatinden farklı.',
                  ),
                ),
              );
              return;
            }
            ref.read(placeProvider.notifier).choose(city);
            _choosing = false;
            _look();
          },
        ),
      );
    }
    final theme = Theme.of(context);
    final dark = Mood.dark.on(null);
    final size = MediaQuery.sizeOf(context);
    return Theme(
      data: theme.copyWith(
        brightness: Brightness.dark,
        extensions: [dark],
        textTheme: theme.textTheme.apply(
          bodyColor: dark.text,
          displayColor: dark.text,
        ),
      ),
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Material(
          color: night,
          textStyle: theme.textTheme.bodyMedium!.copyWith(color: dark.text),
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onPanUpdate: _drag,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: WindowPainter(
                        sky,
                        _hold,
                        target: _sight,
                        found: _found,
                        textScaler: headingScaler(context),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Geri',
                          color: Colors.white,
                          icon: const Icon(Icons.arrow_back_rounded, size: 28),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: dark.button,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                              ),
                              onPressed: () => setState(() => _choosing = true),
                              child: Text('${sky.city.name} göğü'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                    ),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: size.height * 0.5),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Semantics(liveRegion: true, child: _words(sky)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (sky.visible.isNotEmpty) _choices(sky),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _words(Overhead sky) {
    final sight = _sight;
    if (_atSun) {
      return const PiloSays(
        'Burası Güneş',
        detail: 'Ona çıplak gözle bakma, ekrandan bakmak yeter.',
        pose: 'hello',
      );
    }
    if (sight == null) {
      return PiloSays(
        sky.isDark ? 'Şu an öne çıkan bir ışık yok' : 'Yıldızlar şimdi saklı',
        detail: sky.isDark
            ? 'Biraz sonra yine bak, gök durmadan döner.'
            : 'Gün ışığı onları örtüyor. Hava kararınca birlikte buluruz.',
        pose: 'gaze',
      );
    }
    if (_found) {
      return PiloSays('İşte ${sight.name}!', detail: sight.fact, pose: 'cheer');
    }
    return PiloSays(
      'Aradığımız: ${sight.name}',
      detail: [
        _where,
        if (!_feels) 'Göğü parmağınla kaydır.',
        if (_disturbed)
          'Yakında metal ya da mıknatıs var, yön şaşıyor.'
        else if (_feels && _trust < 2)
          'Pusula emin değil: telefonu havada sekiz çizer gibi çevir.',
      ].join(' '),
      pose: 'gaze',
    );
  }

  Widget _choices(Overhead sky) => SizedBox(
    height: 52,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final sight in sky.visible)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Semantics(
              button: true,
              selected: sight.name == _target,
              inMutuallyExclusiveGroup: true,
              label: '${sight.name}, ${_spoken(sight.place)}',
              excludeSemantics: true,
              onTap: () => _seek(sight.name),
              child: Material(
                color: sight.name == _target
                    ? energyAccents.values.last
                    : Mood.dark.button,
                borderRadius: BorderRadius.circular(26),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _seek(sight.name),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.5,
                      child: Text(
                        sight.name,
                        style: TextStyle(
                          color: sight.name == _target ? ink : Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  String _spoken(Place at) =>
      '${compassNames[(at.azimuth / 45).round() % 8].toLowerCase()}, '
      'ufuktan ${at.altitude.round()} derece yukarıda';
}
