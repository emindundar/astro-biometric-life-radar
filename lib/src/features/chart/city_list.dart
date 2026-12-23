import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/where.dart';

import '../../ui/toy.dart';
import 'cities.dart';

const _bigCities = ['İstanbul', 'Ankara', 'İzmir'];

/// Every city, with a search; one touch chooses.
class CityList extends ConsumerStatefulWidget {
  const CityList({
    super.key,
    required this.question,
    this.detail,
    this.first,
    this.locates = false,
    required this.onChosen,
  });

  final String question;
  final String? detail;

  /// The likeliest answer, on top.
  final City? first;

  /// Offers to ask the phone where it is. Only for the city of now.
  final bool locates;
  final ValueChanged<City> onChosen;

  @override
  ConsumerState<CityList> createState() => _CityListState();
}

class _CityListState extends ConsumerState<CityList> {
  String _query = '';
  bool _locating = false;

  /// Why the phone could not tell.
  String? _lost;

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _lost = null;
    });
    String? lost;
    City? city;
    try {
      city = nearestCity(await ref.read(whereProvider)());
      if (city == null) {
        lost =
            'Listemde yakınında bir şehir yok. Aynı saati kullanan en yakın şehri seç.';
      }
    } on PlatformException catch (error) {
      lost = error.code == 'denied'
          ? 'Konum izni yok, sorun değil: şehrini listeden seç.'
          : 'Yerini bulamadım. Şehrini listeden seç.';
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _lost = lost;
    });
    if (city != null) widget.onChosen(city);
  }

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
    final head = Column(
      children: [
        // Leaves with the keyboard, so the list keeps its room.
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          PiloSays(widget.question, detail: widget.detail),
        if (widget.locates && MediaQuery.viewInsetsOf(context).bottom == 0) ...[
          const SizedBox(height: 12),
          PushButton.text(
            _locating ? 'Bakıyorum...' : 'Konumumdan bul',
            onPressed: _locating ? null : _locate,
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              _lost ??
                  'Yaklaşık konumun bir kez okunur, yalnızca şehrin adı kalır.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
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
      ],
    );
    // One scroll for all: large text leaves no room for a list of its own.
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: head),
        if (found.isEmpty)
          const SliverToBoxAdapter(
            child: Panel(
              child: Text('Listede yok. En yakın büyük şehri seçebilirsin.'),
            ),
          )
        else
          SliverList.separated(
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
        SliverToBoxAdapter(
          child: SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom),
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
