import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_state.dart';
import '../daily/daily_card.dart';

/// Something the user wants to get done, in their own words. The app never
/// reads or judges the words; it only gives them back.
class Job {
  const Job(this.text, this.needs, {this.done});

  final String text;

  /// The least energy a day must have for it.
  final Energy needs;

  /// The [dayKey] it was finished on.
  final String? done;
}

/// The open jobs a day with this [energy] can carry: the heaviest first, then
/// the one that has waited longest.
List<Job> jobsFor(List<Job> jobs, Energy energy) => [
  for (final needs in Energy.values.reversed)
    if (needs.index <= energy.index)
      ...jobs.where((job) => job.done == null && job.needs == needs),
];

final pocketProvider = NotifierProvider<PocketNotifier, List<Job>>(
  PocketNotifier.new,
);

/// Kept on the phone only. Open jobs stand oldest first, finished ones in the
/// order they were finished.
class PocketNotifier extends Notifier<List<Job>> {
  static const _key = 'jobs';

  @override
  List<Job> build() => read(ref.watch(prefsProvider).getString(_key));

  static List<Job> read(String? saved) => [
    if (saved != null)
      for (final job in jsonDecode(saved) as List<dynamic>)
        Job(
          job['text'] as String,
          Energy.values.byName(job['needs'] as String),
          done: job['done'] as String?,
        ),
  ];

  /// With [did], a job that was already done that day.
  Future<void> add(String text, Energy needs, {DateTime? did}) => _keep([
    ...state,
    Job(text, needs, done: did == null ? null : dayKey(did)),
  ]);

  Future<void> finish(Job job, DateTime day) => _change(
    job,
    (rest) => [...rest, Job(job.text, job.needs, done: dayKey(day))],
  );

  /// It came out today, so it stays the next one to come out.
  Future<void> reopen(Job job) =>
      _change(job, (rest) => [Job(job.text, job.needs), ...rest]);

  Future<void> remove(Job job) => _change(job, (rest) => rest);

  Future<void> putBack(Job job, int place) =>
      _keep([...state]..insert(place.clamp(0, state.length), job));

  Future<void> _change(Job job, List<Job> Function(List<Job> rest) next) {
    var place = state.indexOf(job);
    if (place < 0) {
      final text = jsonEncode(_write(job));
      place = state.indexWhere((other) => jsonEncode(_write(other)) == text);
    }
    if (place < 0) return Future.value();
    return _keep(next([...state]..removeAt(place)));
  }

  static Map<String, Object> _write(Job job) => {
    'text': job.text,
    'needs': job.needs.name,
    'done': ?job.done,
  };

  Future<void> _keep(List<Job> jobs) async {
    state = jobs;
    await ref
        .read(prefsProvider)
        .setString(_key, jsonEncode([for (final job in jobs) _write(job)]));
  }

  Future<void> forget() async {
    state = const [];
    await ref.read(prefsProvider).remove(_key);
  }
}
