import 'package:material_ui/material_ui.dart';

import 'toy.dart';

const askHint = 'Ne demek olduğunu açar';

typedef Meaning = ({String title, String what, String why, String? yours});

const meaningRoute = 'meaning';

Future<void> showMeaning(BuildContext context, Meaning meaning) =>
    showModalBottomSheet<void>(
      context: context,
      routeSettings: const RouteSettings(name: meaningRoute),
      backgroundColor: Mood.of(context).panel,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (context) => _Sheet(meaning),
    );

class _Sheet extends StatelessWidget {
  const _Sheet(this.meaning);

  final Meaning meaning;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget header(String words, TextStyle? style) => Semantics(
      header: true,
      child: Text(words, style: style, textScaler: headingScaler(context)),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            header(meaning.title, text.headlineSmall),
            for (final (title, words) in [
              ('Nedir?', meaning.what),
              ('Neden bakılır?', meaning.why),
              if (meaning.yours case final yours?) ('Sende', yours),
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [header(title, text.titleLarge), Text(words)],
              ),
            Text(
              'Gezegenlerin yeri hesap, anlamı astroloji geleneği.',
              style: text.bodySmall,
            ),
            PushButton.text(
              'Anladım',
              second: true,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class Ask extends StatelessWidget {
  const Ask(
    this.words,
    this.meaning, {
    super.key,
    this.style,
    this.isHeader = true,
    this.isCentered = false,
  });

  final String words;
  final Meaning meaning;
  final TextStyle? style;
  final bool isHeader, isCentered;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      header: isHeader,
      button: true,
      hint: askHint,
      child: InkWell(
        onTap: () => showMeaning(context, meaning),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisAlignment: isCentered
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  words,
                  textAlign: isCentered ? TextAlign.center : null,
                  style:
                      style ??
                      (isHeader
                          ? Theme.of(context).textTheme.titleLarge
                          : null),
                  textScaler: isHeader ? headingScaler(context) : null,
                ),
              ),
              const Icon(Icons.help_outline_rounded, size: 20),
            ],
          ),
        ),
      ),
    ),
  );
}
