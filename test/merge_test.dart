import 'dart:convert';
import 'dart:math';

import 'package:astro/src/core/backup.dart';
import 'package:astro/src/core/merge.dart';
import 'package:flutter_test/flutter_test.dart';

String job(String text, [String? done]) =>
    jsonEncode({'text': text, 'needs': 'low', 'done': ?done});

Saved phone({
  String? birth,
  Map<String, String> days = const {},
  List<String> jobs = const [],
}) => {
  'birth': ?birth,
  if (days.isNotEmpty)
    'days': jsonEncode({
      for (final day in days.entries) day.key: {'energy': day.value},
    }),
  if (jobs.isNotEmpty) 'jobs': '[${jobs.join(',')}]',
};

class Phone {
  Phone(this.saved);
  Saved saved;
  Items? seen;

  Items meet(Items cloud, int now) {
    seen = merge(stamp(seen, saved, now, cloud), cloud);
    saved = join(seen!, saved);
    return seen!;
  }
}

void main() {
  test('what is stored comes back word for word', () {
    final saved = phone(
      birth: '{"date":[1990,1,15]}',
      days: {'2026-12-20': 'mid', '2026-12-21': 'low'},
      jobs: [job('B'), job('A'), job('A'), job('A', '2026-12-20')],
    );
    final items = stamp(null, saved, 5, {});
    expect(join(items, saved), saved);
    expect(decodeCopy(encodeCopy((id: 'x', items: items))).items, items);
  });

  test('a card left half open never erases the answer of another phone', () {
    String day(String entry) => '{"2026-12-25":$entry}';
    const answered = '{"energy":"high","matched":true,"advice":"Dinlen."}';
    const picked = '{"energy":"low","matched":null}';
    final a = Phone({'days': day(answered)}), b = Phone({'days': day(picked)});
    var cloud = a.meet({}, 10);
    cloud = b.meet(cloud, 20);
    a.meet(cloud, 30);
    for (final phone in [a, b]) {
      expect(phone.saved['days'], day(answered));
    }
    final fresh = Phone({'days': day(answered)});
    fresh.meet(Phone({'days': day(picked)}).meet({}, 10), 20);
    expect(fresh.saved['days'], day(answered));
    final early = {'days/2026-12-25': (time: 1, text: answered)};
    final late = {'days/2026-12-25': (time: 2, text: picked)};
    expect(merge(early, late), early);
    expect(merge(late, early), early);
  });

  test('two phones apart keep the work of both', () {
    final start = phone(
      days: {'2026-12-20': 'mid'},
      jobs: [job('A'), job('B')],
    );
    final a = Phone(start), b = Phone({});
    var cloud = a.meet({}, 1);
    cloud = b.meet(cloud, 2);
    expect(b.saved, start);

    a.saved = phone(
      days: {'2026-12-20': 'mid', '2026-12-21': 'high'},
      jobs: [job('B'), job('A', '2026-12-21')],
    );
    b.saved = phone(days: {'2026-12-20': 'mid'}, jobs: [job('A'), job('C')]);
    cloud = a.meet(cloud, 10);
    cloud = b.meet(cloud, 11);
    a.meet(cloud, 12);
    for (final p in [a, b]) {
      expect(jsonDecode(p.saved['jobs']!), hasLength(2));
      expect(p.saved['jobs'], contains(job('A', '2026-12-21')));
      expect(p.saved['jobs'], contains(job('C')));
      expect(p.saved['days'], contains('high'));
    }
  });

  test('a new phone does not write its fresh answers over the old ones', () {
    final cloud = Phone(phone(birth: '"eski"', days: {'2026-12-20': 'mid'}));
    final items = cloud.meet({}, 100);
    final fresh = Phone(phone(birth: '"yanlış"', days: {'2026-12-23': 'low'}))
      ..meet(items, 200);
    expect(fresh.saved['days'], allOf(contains('mid'), contains('low')));
    expect(fresh.saved['birth'], '"eski"');
  });

  test('a removed work leaves no words behind', () {
    final a = Phone(phone(jobs: [job('Gizli iş')]))..meet({}, 1);
    a.saved = {};
    expect(
      encodeCopy((id: 'x', items: a.meet(a.seen!, 2))),
      isNot(contains('Gizli')),
    );
  });

  test('a clock set back does not hide a change', () {
    final a = Phone(phone(days: {'2026-12-20': 'mid'}))..meet({}, 1000);
    a.saved = phone(days: {'2026-12-20': 'low'});
    final cloud = a.meet(a.seen!, 2000);
    a.saved = phone(days: {'2026-12-20': 'high'});
    expect(a.meet(cloud, 3)['days/2026-12-20']!.text, contains('high'));
  });

  test('phones that lose each other\'s writes still end up the same', () {
    final random = Random(7);
    for (var round = 0; round < 200; round++) {
      final phones = [for (var i = 0; i < 3; i++) Phone({})];
      var cloud = <String, Item>{};
      for (var now = 1; now < 40; now++) {
        final p = phones[random.nextInt(3)];
        final before = cloud;
        p.saved = phone(
          days: {'2026-12-${10 + random.nextInt(5)}': 'e${random.nextInt(3)}'},
          jobs: [for (var i = random.nextInt(4); i > 0; i--) job('$i')],
        );
        final written = p.meet(before, now);
        if (random.nextInt(4) > 0) cloud = written;
      }
      for (var again = 0; again < 2; again++) {
        for (final p in phones) {
          cloud = p.meet(cloud, 50 + again);
        }
      }
      Object content(Phone p) => {
        'days': p.saved['days'],
        'jobs': [
          ...jsonDecode(p.saved['jobs'] ?? '[]') as List,
        ].map(jsonEncode).toList()..sort(),
      };
      expect(content(phones[1]), content(phones[0]));
      expect(content(phones[2]), content(phones[0]));
    }
  });

  test('a list this version does not know is left alone', () {
    const letter = (time: 5, text: '{"text":"Selam"}');
    final old = Phone(phone(jobs: [job('A')]))..meet({'x/1/1': letter}, 10);
    expect(old.meet(old.seen!, 20)['x/1/1'], letter);
  });

  test('a phone that would drop the letters cannot read the copy', () {
    final copy = encodeCopy((id: 'x', items: const {}));
    expect(jsonDecode(copy)['version'], 2);
    expect(decodeCopy(copy.replaceFirst('"version":2', '"version":1')).id, 'x');
  });

  test('a file of another kind is refused', () {
    for (final text in ['', '[]', '{}', '{"app":"astro","version":3}']) {
      expect(() => decodeCopy(text), throwsFormatException, reason: text);
    }
  });
}
