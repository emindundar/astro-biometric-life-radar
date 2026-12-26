import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'time_wheel.dart';
import 'touch.dart';
import 'touch_texts.dart';

class PlanetShelf extends StatefulWidget {
  const PlanetShelf(
    this.planets, {
    super.key,
    required this.held,
    required this.onHold,
  });

  final List<Planet> planets;
  final Planet held;
  final ValueChanged<Planet> onHold;

  @override
  State<PlanetShelf> createState() => _PlanetShelfState();
}

class _PlanetShelfState extends State<PlanetShelf> {
  final _shelf = ScrollController();

  @override
  void didUpdateWidget(PlanetShelf old) {
    super.didUpdateWidget(old);
    if (old.held == widget.held || !_shelf.hasClients) return;
    final whole = _shelf.position.maxScrollExtent;
    final to =
        whole *
        widget.planets.indexOf(widget.held) /
        (widget.planets.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _shelf.jumpTo(to);
    } else {
      _shelf.animateTo(
        to,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _shelf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    final PlanetShelf(:planets, :held, :onHold) = widget;
    return SingleChildScrollView(
      controller: _shelf,
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 4,
        children: [
          for (final planet in planets)
            Semantics(
              button: true,
              selected: planet == held,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onHold(planet);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 72),
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                  decoration: BoxDecoration(
                    color: planet == held
                        ? mood.panel
                        : mood.panel.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    spacing: 2,
                    children: [
                      Art('tab_${planetArt[planet]}', size: 44),
                      Text(
                        planetNames[planet]!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
