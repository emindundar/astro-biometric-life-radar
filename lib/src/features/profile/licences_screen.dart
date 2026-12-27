import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';

Future<Map<String, List<String>>> _read() async {
  final texts = <String, List<String>>{};
  await for (final entry in LicenseRegistry.licenses) {
    final text = entry.paragraphs.map((p) => p.text).join('\n\n');
    for (final name in entry.packages) {
      (texts[name] ??= []).add(text);
    }
  }
  final names = texts.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return {for (final name in names) name: texts[name]!};
}

class LicencesScreen extends StatefulWidget {
  const LicencesScreen({super.key});

  @override
  State<LicencesScreen> createState() => _LicencesScreenState();
}

class _LicencesScreenState extends State<LicencesScreen> {
  late final _all = _read();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _all,
    builder: (context, all) {
      final texts = all.data ?? const <String, List<String>>{};
      final names = texts.keys.toList();
      return _Page(
        title: 'Lisanslar',
        count: names.length + 1,
        line: (i) => i == 0
            ? const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Astro\'nun içinde başkalarının paylaştığı yazılımlar da '
                  'var. Hepsine teşekkürler.',
                ),
              )
            : ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(names[i - 1]),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => _Page(
                      title: names[i - 1],
                      count: texts[names[i - 1]]!.length,
                      line: (j) => Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: Text(texts[names[i - 1]]![j]),
                      ),
                    ),
                  ),
                ),
              ),
      );
    },
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.count, required this.line});

  final String title;
  final int count;
  final Widget Function(int index) line;

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    return Scaffold(
      backgroundColor: mood.sky,
      appBar: AppBar(
        backgroundColor: mood.sky,
        scrolledUnderElevation: 0,
        title: Text(title),
        leading: IconButton(
          tooltip: 'Geri',
          icon: const Icon(Icons.arrow_back_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: count,
        itemBuilder: (_, i) => line(i),
      ),
    );
  }
}
