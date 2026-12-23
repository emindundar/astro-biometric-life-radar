import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_state.dart';
import '../../ui/toy.dart';

class LookPicker extends ConsumerWidget {
  const LookPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(themeModeProvider);
    final mood = Mood.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text('Görünüm', style: Theme.of(context).textTheme.titleLarge),
          Row(
            spacing: 10,
            children: [
              for (final (mode, label, hint) in const [
                (ThemeMode.system, 'Otomatik', 'Telefonun ayarına uyar'),
                (ThemeMode.light, 'Gündüz', 'Açık renkler'),
                (ThemeMode.dark, 'Gece', 'Koyu renkler'),
              ])
                Expanded(
                  child: Semantics(
                    container: true,
                    button: true,
                    selected: mode == chosen,
                    inMutuallyExclusiveGroup: true,
                    label: '$label. $hint',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref.read(themeModeProvider.notifier).choose(mode);
                      },
                      child: ExcludeSemantics(
                        child: Column(
                          spacing: 6,
                          children: [
                            Container(
                              height: 84,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: mood.quiet,
                              ),
                              foregroundDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: mode == chosen
                                    ? Border.all(color: mood.text, width: 3)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  if (mode != ThemeMode.dark)
                                    _half(Mood.day.sky, 'sun'),
                                  if (mode != ThemeMode.light)
                                    _half(Mood.dark.sky, 'moon'),
                                ],
                              ),
                            ),
                            MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.2,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontWeight: mode == chosen
                                        ? FontWeight.w900
                                        : FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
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

  Widget _half(Color color, String art) => Expanded(
    child: ColoredBox(
      color: color,
      child: Center(child: Art(art, size: 46)),
    ),
  );
}
