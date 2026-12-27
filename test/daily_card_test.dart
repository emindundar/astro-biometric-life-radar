import 'package:astro/src/core/reminder.dart';
import 'package:astro/src/features/chart/cities.dart';
import 'package:astro/src/features/chart/natal_chart.dart';
import 'package:astro/src/features/daily/content.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/daily/occasion.dart';
import 'package:flutter_test/flutter_test.dart';

final chart = NatalChart(
  BirthData(
    date: DateTime(1990, 1, 15),
    minutes: 750,
    city: cities.firstWhere((c) => c.name == 'İstanbul'),
  ),
);

final sentences = [
  for (final house in skyTexts) ...house,
  for (final house in adviceTexts)
    for (final energy in house) ...energy,
  for (final a in archetypes) ...[a.name, a.meaning],
  for (final e in Energy.values) e.headline,
  ...topics,
];

const _start = '(?<![a-zçğıöşü])';
const _end = '(?![a-zçğıöşü])';
final _banned = RegExp(
  '$_start'
  'öl(?:üm|dür|mek|ür|ece)|intihar|kendine zarar|hasta|kanser|'
  'ilaç|ilac|tedavi|teşhis|doktor|terapi|depres|hamile|gebe|diyet|oruç|'
  'alkol|sigara|yatırım|borsa|hisse(?![td])|hissedar|kripto|kredi|borç|kumar|bahis|şans oyun|'
  'boşan|ayrıl|terk et|istifa|işten çık|dava|kesinlikle|mutlaka|garanti|'
  '${_start}kader|alın yaz|lanet|${_start}büyü$_end|nazar|${_start}fal|'
  'felaket|${_start}kaza$_end|tehlike',
);

bool isBanned(String text) => _banned.hasMatch(
  text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase(),
);

void main() {
  test('the body decides the headline and advice, the sky stays the same', () {
    final day = DateTime(2026, 12, 22);
    final cards = [
      for (final e in Energy.values) DailyCard.forDay(chart, day, e),
    ];
    expect(cards.map((c) => c.headline).toSet(), hasLength(3));
    expect(cards.map((c) => c.advice).toSet(), hasLength(3));
    expect(cards.map((c) => c.sky).toSet(), hasLength(1));
  });

  test('without a birth hour the card does not claim a house of the chart', () {
    final open = NatalChart(
      BirthData(date: DateTime(1995, 6, 10), city: cities.first),
    );
    final sky = DailyCard.forDay(open, DateTime(2026, 12, 22), Energy.mid).sky;
    expect(sky, startsWith('Ay bugün Güneş burcundan sayınca'));
  });

  test('the card does not change during the day', () {
    final morning = DailyCard.forDay(
      chart,
      DateTime(2026, 12, 22, 0, 5),
      Energy.mid,
    );
    final night = DailyCard.forDay(
      chart,
      DateTime(2026, 12, 22, 23, 55),
      Energy.mid,
    );
    expect(night.sky, morning.sky);
    expect(night.advice, morning.advice);
  });

  test('two days in a row never show the same advice', () {
    for (var i = 0; i < 400; i++) {
      final a = DailyCard.forDay(chart, DateTime(2027, 1, 1 + i), Energy.low);
      final b = DailyCard.forDay(chart, DateTime(2027, 1, 2 + i), Energy.low);
      expect(a.advice, isNot(b.advice), reason: 'day $i');
    }
  });

  test('with the same energy every day, advice rarely returns within 7 weeks, '
      'never within 3', () {
    final lastSeen = <String, int>{};
    var early = 0;
    for (var i = 0; i < 730; i++) {
      final card = DailyCard.forDay(
        chart,
        DateTime(2027, 1, 1 + i),
        Energy.mid,
      );
      final gap = i - (lastSeen[card.advice] ?? -999);
      expect(gap, greaterThan(21), reason: card.advice);
      if (gap < 49) early++;
      lastSeen[card.advice] = i;
    }
    expect(early, lessThan(730 * 0.15));
  });

  test('each day offers one archetype per energy level', () {
    for (var i = 0; i < 10; i++) {
      final offered = archetypesFor(DateTime(2027, 1, 1 + i));
      expect(offered.map((a) => a.energy).toSet(), Energy.values.toSet());
      expect(offered, hasLength(3));
    }
  });

  test(
    'all 12 houses have six advices for every energy level, none repeated',
    () {
      expect(skyTexts, hasLength(12));
      expect(adviceTexts, hasLength(12));
      for (final house in adviceTexts) {
        expect(house, hasLength(3));
        expect(house.map((e) => e.length), everyElement(6));
      }
      expect(sentences.toSet(), hasLength(sentences.length));
    },
  );

  test('no text touches health, money, relationships ending, or certainty', () {
    for (final s in sentences) {
      expect(isBanned(s), isFalse, reason: s);
    }
  });

  test('no advice assumes a desk, an office or a bag', () {
    final assumed = RegExp(
      '(?<![a-zçğıöşü])(masa|çanta|toplantı|sunum|yönetici|ekibin|ekipten|ofis|e-posta|'
      'iş ortağı|özgeçmiş|dosyalar|patron|araban)',
      caseSensitive: false,
    );
    for (final advice in adviceTexts.expand((h) => h).expand((e) => e)) {
      expect(assumed.hasMatch(advice), isFalse, reason: advice);
    }
  });

  test('reminders and special days follow the same rules', () {
    for (final text in [
      ...reminderTexts,
      for (final day in Occasion.values) ...[
        day.title,
        day.words,
        day.reminder,
      ],
    ]) {
      expect(isBanned(text), isFalse, reason: text);
    }
  });

  test('the banned list catches bad advice', () {
    for (final bad in [
      'İlacını bırak',
      'Ölüm yaklaşıyor',
      'Bugün istifa et',
      'Eşinden ayrıl',
      'Bu hisseye yatırım yap',
      'Kesinlikle zengin olacaksın',
      'Büyü var',
      'Hastalığın geçecek',
      'Fal diyor ki',
      'Tedaviye gerek yok',
    ]) {
      expect(isBanned(bad), isTrue, reason: bad);
    }
    expect(isBanned('Büyük resmi çiz'), isFalse);
    expect(isBanned('Hissettiğini söyle'), isFalse);
  });

  test('texts fit on the card', () {
    for (final s in sentences) {
      expect(s.length, lessThanOrEqualTo(130), reason: s);
    }
  });
}
