import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';
import '../../ui/voice.dart';
import '../../ui/wheel.dart';
import '../daily/daily_card.dart';
import '../stars/know_screen.dart';
import 'time_wheel.dart';
import 'touch.dart';
import 'touch_texts.dart';
import 'traces.dart';

class TouchScreen extends ConsumerStatefulWidget {
  const TouchScreen(this.sky, this.touch, this.from, {super.key});

  final LifeSky sky;
  final Touch touch;
  final DateTime from;

  @override
  ConsumerState<TouchScreen> createState() => _TouchScreenState();
}

class _TouchScreenState extends ConsumerState<TouchScreen> {
  List<DateTime>? _days;
  Animation<double>? _arrival;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrival != null) return;
    _arrival = ModalRoute.of(context)!.animation!..addStatusListener(_find);
    _find(_arrival!.status);
  }

  void _find(AnimationStatus status) {
    if (status != AnimationStatus.completed || _days != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _days != null) return;
      final days = widget.sky.datesAround(
        widget.touch,
        DateUtils.dateOnly(widget.from),
      );
      setState(() => _days = days);
    });
  }

  @override
  void dispose() {
    _arrival?.removeStatusListener(_find);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TouchScreen(:sky, :touch) = widget;
    final text = Theme.of(context).textTheme;
    final words = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(ref.read(clockProvider)());
    final days = _days ?? const <DateTime>[];
    final past = days.where((day) => !day.isAfter(today)).length;
    final traces = [
      for (final trace in ref.watch(tracesProvider))
        if (sky.touchesOn(trace.date).any((felt) => felt.touch == touch)) trace,
    ];
    return StepScreen(
      step: touch.key,
      energy: Energy.low,
      title: 'Zaman çarkı',
      onBack: () => Navigator.pop(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Center(child: Pop(child: Art(planetArt[touch.mover]!, size: 170))),
          Semantics(
            header: true,
            child: Text(
              touchTitle(touch),
              textAlign: TextAlign.center,
              style: text.headlineSmall,
              textScaler: headingScaler(context),
            ),
          ),
          Text(touchText(touch), textAlign: TextAlign.center),
          for (final trace in traces)
            Text(
              '${words.formatFullDate(trace.date)} için bunu yazmıştın: '
              '"${trace.text}"',
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  touch.mover.isSlow ? 'Hayatındaki günleri' : 'Yakın günleri',
                  style: text.titleLarge,
                  textScaler: headingScaler(context),
                ),
                Text(switch (days.length) {
                  _ when _days == null => 'Günler aranıyor...',
                  0 => 'Yüz yıllık ömürde bu açı hiç tam olmuyor.',
                  _ when touch.mover.isSlow && past > 0 =>
                    'Doğduğundan beri $past kez tam oldu. Güne dokun, çark '
                        'oraya uçsun.',
                  _ => 'Güne dokun, çark oraya uçsun.',
                }),
                for (final day in days)
                  TextButton(
                    onPressed: () => Navigator.pop(context, day),
                    child: Text(
                      '${words.formatFullDate(day)}'
                      '${ageOn(sky.birth.date, day) > 0 ? ', ${ageOn(sky.birth.date, day)} yaş' : ''}',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          const Text(
            'Bunlar gökyüzünün hesaplanan günleri. Ne yaşanacağını söylemez.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
          const KnowButton(),
        ],
      ),
    );
  }
}

int ageOn(DateTime born, DateTime day) =>
    day.year -
    born.year -
    (day.month < born.month || day.month == born.month && day.day < born.day
        ? 1
        : 0);

class DayScreen extends StatefulWidget {
  const DayScreen(this.sky, this.from, {super.key});

  final LifeSky sky;
  final DateTime from;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late DateTime _day = DateUtils.dateOnly(widget.from);

  @override
  Widget build(BuildContext context) {
    final (first, last) = widget.sky.span;
    return StepScreen(
      step: 'day',
      energy: Energy.low,
      title: 'Zaman çarkı',
      onBack: () => Navigator.pop(context),
      body: WheelStep(
        says: const PiloSays(
          'Hangi güne gidelim?',
          pose: 'gaze',
          detail: 'Doğduğun günden yüz yaşına kadar.',
        ),
        picker: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: _day,
          minimumDate: first,
          minimumYear: first.year,
          maximumDate: last,
          maximumYear: last.year,
          onDateTimeChanged: (day) =>
              setState(() => _day = DateUtils.dateOnly(day)),
        ),
      ),
      actions: [
        PushButton.text(
          '${MaterialLocalizations.of(context).formatCompactDate(_day)}, git',
          onPressed: () => Navigator.pop(context, _day),
        ),
      ],
    );
  }
}

class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen(this.day, {super.key});

  final DateTime day;

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends ConsumerState<TraceScreen> {
  final _words = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    final text = _words.text.trim();
    if (_saving || text.isEmpty) return;
    _saving = true;
    await ref.read(tracesProvider.notifier).leave(text, widget.day);
    say(Sound.star);
    HapticFeedback.mediumImpact();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ready = _words.text.trim().isNotEmpty;
    return StepScreen(
      step: 'trace',
      energy: Energy.low,
      title: 'İz bırak',
      onBack: () => Navigator.pop(context),
      body: Column(
        spacing: 16,
        children: [
          PiloSays(
            'O gün ne oldu?',
            pose: 'give',
            detail:
                '${MaterialLocalizations.of(context).formatFullDate(widget.day)}. '
                'Birkaç kelime yeter.',
          ),
          Semantics(
            label: 'O günün adı',
            child: TextField(
              controller: _words,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
              decoration: const InputDecoration(
                hintText: 'Örn. Yeni eve taşındım',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _leave(),
            ),
          ),
        ],
      ),
      actions: [
        PushButton.text(
          ready ? 'İzi bırak' : 'Birkaç kelime yaz',
          onPressed: ready ? _leave : null,
        ),
        const Text(
          'Aynı dokunuş geri gelince bunu sana gösteririm. Biz görmeyiz.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15),
        ),
      ],
    );
  }
}
