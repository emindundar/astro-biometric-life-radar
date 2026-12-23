import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../chart/cities.dart';
import 'two.dart';

final peopleProvider = NotifierProvider<PeopleNotifier, List<Person>>(
  PeopleNotifier.new,
);

/// The people the user added, kept on the phone only.
class PeopleNotifier extends Notifier<List<Person>> {
  static const _key = 'people';

  @override
  List<Person> build() => read(ref.watch(prefsProvider).getString(_key));

  static List<Person> read(String? saved) => [
    if (saved != null)
      for (final person in jsonDecode(saved) as List<dynamic>)
        Person(
          person['name'] as String,
          DateTime.parse(person['born'] as String),
          minutes: person['minutes'] as int?,
          city: cities.where((c) => c.name == person['city']).firstOrNull,
        ),
  ];

  /// In place of [old], or at the end.
  Future<void> save(Person person, {Person? old}) {
    final place = old == null ? -1 : _placeOf(old);
    return _keep(
      place < 0 ? [...state, person] : ([...state]..[place] = person),
    );
  }

  Future<void> remove(Person person) => switch (_placeOf(person)) {
    < 0 => Future.value(),
    final place => _keep([...state]..removeAt(place)),
  };

  int _placeOf(Person person) {
    final same = state.indexOf(person);
    if (same >= 0) return same;
    final text = jsonEncode(_write(person));
    return state.indexWhere((p) => jsonEncode(_write(p)) == text);
  }

  static Map<String, Object> _write(Person person) => {
    'name': person.name,
    'born': dayKey(person.born),
    'minutes': ?person.minutes,
    'city': ?person.city?.name,
  };

  Future<void> _keep(List<Person> people) async {
    state = people;
    await ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode([for (final person in people) _write(person)]),
        );
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
  }
}
