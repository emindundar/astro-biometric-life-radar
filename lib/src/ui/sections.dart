import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/mail/letter.dart';
import '../features/stars/natal.dart';
import '../features/stars/reading_texts.dart';
import '../features/time/traces.dart';
import '../core/app_state.dart';
import 'explain.dart';
import 'toy.dart';

enum Section {
  today('Bugün', 'sun'),
  sign('Burcum', 'star'),
  sky('Gökyüzü', 'scope'),
  log('Günlüğüm', 'book');

  const Section(this.label, this.art);

  final String label, art;
}

class SectionNotifier extends Notifier<Section> {
  @override
  Section build() => Section.today;

  void go(Section section) => state = section;
}

final sectionProvider = NotifierProvider.autoDispose<SectionNotifier, Section>(
  SectionNotifier.new,
);

class SectionBar extends ConsumerWidget {
  const SectionBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mood = Mood.of(context);
    final open = ref.watch(sectionProvider);
    final sign = signArt[ref.watch(natalProvider)?.sun];
    final hasMail =
        ref.watch(lettersProvider).arrived(ref.read(clockProvider)()) != null;
    final hasEcho =
        ref.watch(echoProvider(dayKey(ref.read(clockProvider)()))) != null;
    return Material(
      color: mood.panel,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final section in Section.values)
              Expanded(
                child: _Tab(
                  section,
                  art: section == Section.sign
                      ? sign ?? section.art
                      : section.art,
                  isOpen: section == open,
                  news: switch (section) {
                    Section.sky when hasMail => 'mektubun var',
                    Section.sign when hasEcho => 'bıraktığın bir iz geri döndü',
                    _ => null,
                  },
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(sectionProvider.notifier).go(section);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(
    this.section, {
    required this.art,
    required this.isOpen,
    required this.news,
    required this.onTap,
  });

  final Section section;
  final String art;
  final bool isOpen;
  final String? news;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    return Semantics(
      button: true,
      selected: isOpen,
      label: [section.label, ?news].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 48,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: isOpen ? 1 : 0),
                    duration: Duration(
                      milliseconds: MediaQuery.disableAnimationsOf(context)
                          ? 0
                          : isOpen
                          ? 520
                          : 160,
                    ),
                    curve: isOpen ? Curves.easeOutBack : Curves.easeOutCubic,
                    builder: (_, t, child) => Opacity(
                      opacity: (0.5 + 0.5 * t).clamp(0, 1),
                      child: Transform.scale(
                        scale: 0.84 + 0.16 * t,
                        alignment: Alignment.bottomCenter,
                        child: child,
                      ),
                    ),
                    child: Art('tab_$art', size: 36),
                  ),
                  if (news != null)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: coral,
                          border: Border.all(color: mood.panel, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    section.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isOpen ? FontWeight.w900 : FontWeight.w700,
                      color: isOpen ? mood.text : mood.onQuiet,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Segments extends StatelessWidget {
  const Segments(
    this.names, {
    super.key,
    required this.open,
    required this.onOpen,
    this.news,
  });

  final List<String> names;
  final int open;
  final int? news;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final style = DefaultTextStyle.of(
      context,
    ).style.copyWith(fontSize: 17, fontWeight: FontWeight.w900);
    final widest = names
        .map(
          (name) => TextPainter.computeWidth(
            text: TextSpan(text: name, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          ),
        )
        .reduce(max);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Color.alphaBlend(
          mood.text.withValues(alpha: 0.08),
          mood.panel.withValues(alpha: 0.55),
        ),
        shape: const StadiumBorder(),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: Duration(milliseconds: still ? 0 : 320),
              curve: Curves.easeOutCubic,
              alignment: Alignment(open * 2 / (names.length - 1) - 1, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / names.length,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: mood.text,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == open,
                    hint: i == news ? 'Yenisi var' : null,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onOpen(i);
                      },
                      child: Container(
                        height: 50,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: Duration(milliseconds: still ? 0 : 200),
                            style: style.copyWith(
                              color: i == open ? mood.sky : mood.text,
                            ),
                            child: Badge(
                              isLabelVisible: i == news && i != open,
                              backgroundColor: coral,
                              smallSize: 9,
                              offset: const Offset(9, -3),
                              child: SizedBox(
                                width: widest.ceilToDouble(),
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                ),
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
        ],
      ),
    );
  }
}

class ToyPicker extends StatelessWidget {
  const ToyPicker(
    this.toys, {
    super.key,
    required this.open,
    required this.onOpen,
  });

  final List<({String art, String name})> toys;
  final int open;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final style = DefaultTextStyle.of(
      context,
    ).style.copyWith(fontSize: 15, fontWeight: FontWeight.w900);
    final longest = toys
        .map(
          (toy) => TextPainter.computeWidth(
            text: TextSpan(text: toy.name, style: style),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          ),
        )
        .reduce(max);
    return LayoutBuilder(
      builder: (_, room) {
        final across = (room.maxWidth / (longest + 22)).floor().clamp(
          1,
          toys.length,
        );
        return Wrap(
          alignment: WrapAlignment.center,
          runSpacing: 12,
          children: [
            for (final (i, toy) in toys.indexed)
              SizedBox(
                width: room.maxWidth / across,
                child: Semantics(
                  button: true,
                  selected: i == open,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onOpen(i);
                    },
                    child: Column(
                      spacing: 4,
                      children: [
                        AnimatedScale(
                          scale: i == open ? 1 : 0.78,
                          duration: Duration(milliseconds: still ? 0 : 420),
                          curve: Curves.easeOutBack,
                          child: LayoutBuilder(
                            builder: (_, box) =>
                                Art(toy.art, size: box.maxWidth.clamp(40, 104)),
                          ),
                        ),
                        AnimatedContainer(
                          duration: Duration(milliseconds: still ? 0 : 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: ShapeDecoration(
                            color: i == open
                                ? mood.text
                                : mood.text.withValues(alpha: 0),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            toy.name,
                            maxLines: 1,
                            style: style.copyWith(
                              color: i == open ? mood.sky : mood.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class SideNote extends StatelessWidget {
  const SideNote(
    this.art,
    this.title,
    this.words, {
    super.key,
    this.picture,
    this.action,
    this.ask,
  });

  final Meaning? ask;
  final String art, title, words;
  final Widget? picture, action;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) >= 13;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        if (ask case final meaning?)
          Ask(title, meaning)
        else
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textScaler: headingScaler(context),
            ),
          ),
        Text(words),
        ?action,
      ],
    );
    final toy = picture ?? Art(art, size: 72);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [toy, column],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                toy,
                Expanded(child: column),
              ],
            ),
    );
  }
}
