import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../daily/occasion.dart';

class Letter {
  const Letter(
    this.text, {
    required this.written,
    required this.opens,
    this.read = false,
  });

  final String text;
  final String written;
  final String opens;
  final bool read;

  bool hasArrived(DateTime now) => dayKey(now).compareTo(opens) >= 0;
}

DateTime returnNight(DateTime from) {
  var night = DateTime(from.year, from.month, from.day + 7, 12);
  while (!isFullMoon(night)) {
    night = DateTime(night.year, night.month, night.day + 1, 12);
  }
  return night;
}

final lettersProvider = NotifierProvider<LettersNotifier, List<Letter>>(
  LettersNotifier.new,
);

extension Mail on List<Letter> {
  Letter? arrived(DateTime now) =>
      where((letter) => !letter.read && letter.hasArrived(now)).firstOrNull;

  Letter? away(DateTime now) => ([
    for (final letter in this)
      if (!letter.read && !letter.hasArrived(now)) letter,
  ]..sort((a, b) => a.opens.compareTo(b.opens))).firstOrNull;

  List<Letter> get kept => [
    for (final letter in reversed)
      if (letter.read) letter,
  ];
}

class LettersNotifier extends Notifier<List<Letter>> {
  static const _key = 'letters';
  static const _draftKey = 'letterDraft';

  @override
  List<Letter> build() => read(ref.watch(prefsProvider).getString(_key));

  static List<Letter> read(String? saved) => [
    if (saved != null)
      for (final letter in jsonDecode(saved) as List<dynamic>)
        Letter(
          letter['text'] as String,
          written: letter['written'] as String,
          opens: letter['opens'] as String,
          read: letter['read'] as bool,
        ),
  ];

  String get draft => ref.read(prefsProvider).getString(_draftKey) ?? '';

  Future<void> keepDraft(String text) =>
      ref.read(prefsProvider).setString(_draftKey, text);

  Future<Letter> send(String text, DateTime now) async {
    final letter = Letter(
      text,
      written: dayKey(now),
      opens: dayKey(returnNight(now)),
    );
    await _keep([...state, letter]);
    await ref.read(prefsProvider).remove(_draftKey);
    return letter;
  }

  Future<Letter> open(Letter letter) async {
    final opened = Letter(
      letter.text,
      written: letter.written,
      opens: letter.opens,
      read: true,
    );
    final place = _placeOf(letter);
    if (place >= 0) await _keep([...state]..[place] = opened);
    return opened;
  }

  Future<void> remove(Letter letter) => switch (_placeOf(letter)) {
    < 0 => Future.value(),
    final place => _keep([...state]..removeAt(place)),
  };

  int _placeOf(Letter letter) {
    final text = jsonEncode(_write(letter));
    return state.indexWhere((other) => jsonEncode(_write(other)) == text);
  }

  static Map<String, Object> _write(Letter letter) => {
    'text': letter.text,
    'written': letter.written,
    'opens': letter.opens,
    'read': letter.read,
  };

  Future<void> _keep(List<Letter> letters) async {
    state = letters;
    await ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode([for (final letter in letters) _write(letter)]),
        );
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
    await ref.read(prefsProvider).remove(_draftKey);
  }
}
