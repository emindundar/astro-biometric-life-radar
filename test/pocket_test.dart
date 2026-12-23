import 'package:astro/src/core/app_state.dart';
import 'package:astro/src/features/daily/daily_card.dart';
import 'package:astro/src/features/pocket/pocket.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const light = Job('Çiçekleri sula', Energy.low);
  const mid = Job('Faturayı öde', Energy.mid);
  const heavy = Job('Dolabı boşalt', Energy.high);
  const jobs = [light, heavy, mid];

  test('a tired day never gets a job that is too heavy', () {
    expect(jobsFor(jobs, Energy.low), [light]);
    expect(jobsFor(const [heavy, mid], Energy.low), isEmpty);
  });

  test('the heaviest job the day can carry comes first, then the oldest', () {
    expect(jobsFor(jobs, Energy.high), [heavy, mid, light]);
    const older = Job('Dedemi ara', Energy.mid);
    expect(jobsFor(const [older, mid], Energy.mid), [older, mid]);
  });

  test('a finished job does not come out again', () {
    const done = Job('Faturayı öde', Energy.mid, done: '2026-12-22');
    expect(jobsFor(const [done, light], Energy.high), [light]);
  });

  test('the pocket survives a restart word for word', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer start() =>
        ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
    final first = start();
    final pocket = first.read(pocketProvider.notifier);
    await pocket.add('"Şu" işi bitir', Energy.high);
    await pocket.add('Annemi ara', Energy.low);
    await pocket.finish(
      first.read(pocketProvider).last,
      DateTime(2026, 12, 22),
    );

    final again = start().read(pocketProvider);
    expect(again.map((j) => j.text), ['"Şu" işi bitir', 'Annemi ara']);
    expect(again.map((j) => j.needs), [Energy.high, Energy.low]);
    expect(again.map((j) => j.done), [null, '2026-12-22']);
  });

  test('of two equal jobs only the touched one is finished', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final box = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    final pocket = box.read(pocketProvider.notifier);
    await pocket.add('Su al', Energy.low);
    await pocket.add('Su al', Energy.low);
    await pocket.finish(box.read(pocketProvider).last, DateTime(2026, 12, 22));
    expect(box.read(pocketProvider).map((j) => j.done), [null, '2026-12-22']);
  });
}
