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
  Future<void> save(Person person, {Person? old}) => _keep(
    old == null
        ? [...state, person]
        : [for (final p in state) identical(p, old) ? person : p],
  );

  Future<void> remove(Person person) =>
      _keep([...state.where((p) => !identical(p, person))]);

  Future<void> _keep(List<Person> people) async {
    state = people;
    await ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode([
            for (final person in people)
              {
                'name': person.name,
                'born': dayKey(person.born),
                'minutes': ?person.minutes,
                'city': ?person.city?.name,
              },
          ]),
        );
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
  }
}
