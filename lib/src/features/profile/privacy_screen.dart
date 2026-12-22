import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';

/// What is kept and where. The store needs the same text on the web, so it
/// lives in one file.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static final _text = rootBundle.loadString('assets/gizlilik.txt');

  @override
  Widget build(BuildContext context) {
    final mood = Mood.of(context);
    return Scaffold(
      backgroundColor: mood.sky,
      appBar: AppBar(
        backgroundColor: mood.sky,
        scrolledUnderElevation: 0,
        title: const Text('Gizlilik'),
        leading: IconButton(
          tooltip: 'Geri',
          icon: const Icon(Icons.arrow_back_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder(
          future: _text,
          builder: (context, text) => ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              for (final (i, part)
                  in (text.data ?? '').trim().split('\n\n').indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: i == 0 ? Panel(child: Text(part)) : _part(part),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A heading on its own line, then the words.
  Widget _part(String part) => Builder(
    builder: (context) {
      final [title, ...rest] = part.split('\n');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          Text(rest.join('\n')),
        ],
      );
    },
  );
}
