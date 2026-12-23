import 'package:material_ui/material_ui.dart';

import '../../ui/toy.dart';
import 'cities.dart';

const _bigCities = ['İstanbul', 'Ankara', 'İzmir'];

/// Every city, with a search; one touch chooses.
class CityList extends StatefulWidget {
  const CityList({
    super.key,
    required this.question,
    this.detail,
    this.first,
    required this.onChosen,
  });

  final String question;
  final String? detail;

  /// The likeliest answer, on top.
  final City? first;
  final ValueChanged<City> onChosen;

  @override
  State<CityList> createState() => _CityListState();
}

class _CityListState extends State<CityList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // Without a search, the likeliest answers come first.
    final first = widget.first;
    final likely = first == null
        ? _bigCities.map((name) => cities.firstWhere((c) => c.name == name))
        : [first];
    final found = _query.isEmpty
        ? {...likely, ...cities}.toList()
        : cities.where((c) => _fold(c.name).contains(_fold(_query))).toList();
    return Column(
      children: [
        // Leaves with the keyboard, so the list keeps its room.
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          PiloSays(widget.question, detail: widget.detail),
        const SizedBox(height: 12),
        TextField(
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            hintText: 'Şehir ara',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: found.isEmpty
              ? const Align(
                  alignment: Alignment.topCenter,
                  child: Panel(
                    child: Text(
                      'Listede yok. En yakın büyük şehri seçebilirsin.',
                    ),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.only(
                    bottom: 16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: found.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => PushButton(
                    second: true,
                    onPressed: () => widget.onChosen(found[i]),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(found[i].name),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Lets "istanbul", "Istanbul" and "İstanbul" find the same city.
String _fold(String text) {
  const from = 'İIıŞşĞğÜüÖöÇç';
  const to = 'iiissgguuoocc';
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char.toLowerCase() : to[i]);
  }
  return buffer.toString();
}
