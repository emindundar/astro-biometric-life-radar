import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'backup.dart';

typedef Item = ({int time, String? text});

typedef Items = Map<String, Item>;

const _lists = ['jobs', 'people', 'letters', 'traces'];

const _kinds = ['birth', 'place', 'days', ..._lists];

Items stamp(Items? seen, Saved saved, int now, Items cloud) {
  final here = _split(saved);
  final before = seen ?? cloud;
  Item changed(String key, String? text) =>
      (time: max(now, (before[key]?.time ?? 0) + 1), text: text);

  return {
    for (final MapEntry(:key, :value) in here.entries)
      key: switch (before[key]) {
        final old? when old.text == value => old,
        final old?
            when seen == null &&
                old.text != null &&
                _wins(key, old, (time: old.time - 1, text: value)) =>
          old,
        _ => changed(key, value),
      },
    for (final MapEntry(:key, value: old)
        in (seen ?? const <String, Item>{}).entries)
      if (!here.containsKey(key))
        key: old.text == null || !_kinds.contains(key.split('/').first)
            ? old
            : changed(key, null),
  };
}

Items merge(Items a, Items b) => {
  ...a,
  for (final MapEntry(:key, value: other) in b.entries)
    key: switch (a[key]) {
      final mine? when _wins(key, mine, other) => mine,
      _ => other,
    },
};

bool _wins(String key, Item a, Item b) {
  if (key.startsWith('days/') && a.text != null && b.text != null) {
    final answered = _isAnswered(a.text!);
    if (answered != _isAnswered(b.text!)) return answered;
  }
  if (a.time != b.time) return a.time > b.time;
  return (a.text ?? '').compareTo(b.text ?? '') >= 0;
}

bool _isAnswered(String day) =>
    (jsonDecode(day) as Map<String, dynamic>)['matched'] != null;

Saved join(Items items, Saved here) {
  final known = _split(here).keys.toList();
  int place(String key) {
    final i = known.indexOf(key);
    return i < 0 ? known.length : i;
  }

  final keys =
      [
        for (final MapEntry(:key, :value) in items.entries)
          if (value.text != null) key,
      ]..sort((a, b) {
        final byPlace = place(a).compareTo(place(b));
        if (byPlace != 0) return byPlace;
        final byTime = items[a]!.time.compareTo(items[b]!.time);
        return byTime != 0 ? byTime : a.compareTo(b);
      });
  Iterable<String> within(String list) =>
      keys.where((key) => key.startsWith('$list/'));
  String text(String key) => items[key]!.text!;

  final days = within('days').toList()..sort();
  return {
    for (final key in ['birth', 'place'])
      if (items[key]?.text case final value?) key: value,
    if (days.isNotEmpty)
      'days': jsonEncode({
        for (final key in days) key.substring(5): jsonDecode(text(key)),
      }),
    for (final list in _lists)
      if (within(list).isNotEmpty)
        list: jsonEncode([
          for (final key in within(list)) jsonDecode(text(key)),
        ]),
  };
}

Map<String, String> _split(Saved saved) {
  final result = <String, String>{
    for (final key in ['birth', 'place']) key: ?saved[key],
  };
  if (saved['days'] case final days?) {
    for (final day in (jsonDecode(days) as Map<String, dynamic>).entries) {
      result['days/${day.key}'] = jsonEncode(day.value);
    }
  }
  for (final list in _lists) {
    if (saved[list] case final all?) {
      for (final one in jsonDecode(all) as List<dynamic>) {
        final text = jsonEncode(one);
        final name = '$list/${sha256.convert(utf8.encode(text))}';
        var count = 1;
        while (result.containsKey('$name/$count')) {
          count++;
        }
        result['$name/$count'] = text;
      }
    }
  }
  return result;
}

String encodeErased() =>
    jsonEncode({'app': 'astro', 'version': 1, 'erased': true});

bool isErased(String source) {
  try {
    return (jsonDecode(source) as Map<String, dynamic>)['erased'] == true;
  } on Object {
    return false;
  }
}

typedef Copy = ({String id, Items items});

String newId() {
  final random = Random.secure();
  return [for (var i = 0; i < 4; i++) random.nextInt(1 << 32)].join('-');
}

String encodeCopy(Copy copy) => jsonEncode({
  'app': 'astro',
  'version': 2,
  'id': copy.id,
  'items': {
    for (final MapEntry(:key, :value) in copy.items.entries)
      key: {'time': value.time, 'text': ?value.text},
  },
});

Copy decodeCopy(String source) {
  try {
    final file = jsonDecode(source) as Map<String, dynamic>;
    if (file['app'] != 'astro' || ![1, 2].contains(file['version'])) {
      throw const FormatException();
    }
    return (
      id: file['id'] as String,
      items: {
        for (final MapEntry(:key, :value)
            in (file['items'] as Map<String, dynamic>).entries)
          key: (time: value['time'] as int, text: value['text'] as String?),
      },
    );
  } on Object catch (error) {
    throw FormatException('$error');
  }
}
