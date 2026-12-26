import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/sections.dart';
import '../../ui/toy.dart';
import '../../ui/voice.dart';
import '../chart/natal_chart.dart';
import '../sky/share_card.dart';
import 'reading_texts.dart';

class Riddle {
  Riddle(DateTime day)
    : _number =
          DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;

  static const _others = [(5, 7), (1, 6), (3, 10), (2, 9), (5, 11)];

  final int _number;

  int get _place => _number * 5 % 12;

  String get answer => signs[_place];

  String get words {
    final sign = signTexts[answer]!;
    return switch (_number ~/ 12 % 3) {
      0 => sign.core,
      1 => 'En güzel yanın: ${sign.gift}',
      _ => 'Seni zorlayan: ${sign.knot}',
    };
  }

  late final List<String> choices = _choices();

  List<String> _choices() {
    final (a, b) = _others[_number % _others.length];
    final others = [
      for (final by in [a, b]) signs[(_place + by) % 12],
    ];
    return others..insert((_number * 7 ~/ 4 + _number ~/ 12) % 3, answer);
  }
}

class RiddlePanel extends StatefulWidget {
  const RiddlePanel(this.riddle, {super.key});

  final Riddle riddle;

  @override
  State<RiddlePanel> createState() => _RiddlePanelState();
}

class _RiddlePanelState extends State<RiddlePanel> {
  String? _guess;

  bool get _isSolved => _guess == widget.riddle.answer;

  void _try(String sign) {
    if (_isSolved || sign == _guess) return;
    setState(() => _guess = sign);
    HapticFeedback.selectionClick();
    say(_isSolved ? Sound.yes : Sound.hmm);
  }

  @override
  Widget build(BuildContext context) {
    final riddle = widget.riddle;
    final text = Theme.of(context).textTheme;
    final guess = _guess;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Bunu hangi burca söyledim?',
              textAlign: TextAlign.center,
              style: text.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
          Text(
            riddle.words,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          ToyPicker(
            [
              for (final sign in riddle.choices)
                (art: signArt[sign]!, name: sign),
            ],
            open: guess == null ? -1 : riddle.choices.indexOf(guess),
            onOpen: (i) => _try(riddle.choices[i]),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              guess == null
                  ? 'Birine dokun.'
                  : _isSolved
                  ? 'Bildin, $guess! Yarın yenisini sorarım.'
                  : '$guess değil. Bir daha bak.',
              textAlign: TextAlign.center,
            ),
          ),
          ShareButton(
            'Arkadaşına sor',
            quiet: true,
            draw: () => drawRiddleCard(riddle),
          ),
        ],
      ),
    );
  }
}

Future<Uint8List> drawRiddleCard(Riddle riddle) => drawStory((canvas) async {
  writeLine(canvas, 'Bu hangi burç?', top: 260, size: 92, title: true);
  writeLine(canvas, riddle.words, top: 480, size: 56);
  final toys = <ui.Image>[];
  for (final (i, sign) in riddle.choices.indexed) {
    final left = 60 + i * 330.0;
    final toy = await loadArt(signArt[sign]!);
    toys.add(toy);
    paintImage(
      canvas: canvas,
      rect: Rect.fromLTWH(left, 940, 300, 300),
      image: toy,
      fit: BoxFit.contain,
      filterQuality: ui.FilterQuality.high,
    );
    writeLine(
      canvas,
      sign,
      top: 1260,
      size: 56,
      title: true,
      left: left,
      width: 300,
    );
  }
  writeLine(canvas, 'Bil bakalım!', top: 1500, size: 60, title: true);
  writeLine(canvas, 'Astro', top: 1640, size: 40);
  return toys;
});
