// Job queue tests (Level 13 Architect): 6 tests. Run: python tools/run_tests.py
import 'dart:io';
import '../lib/jobs.dart';

void check(bool ok, String what) {
  if (!ok) throw StateError(what);
}

var t = 0;
Jobs fresh() {
  t = 0;
  return Jobs(null, () => t);
}

final Map<String, Handler> ok = {'export': (p) {}};
final Map<String, Handler> fails = {'export': (p) => throw StateError('partner did not answer')};

void testAddThenRun() {
  final q = fresh(), id = q.add('export', {});
  check(q.get(id)!.state == 'waiting', 'a new job waits');
  check(q.runOnce(ok)!.state == 'done' && q.runOnce(ok) == null, 'the worker runs it once');
}

void testOldestFirst() {
  final q = fresh();
  q.add('export', {'n': 1});
  t = 5;
  q.add('export', {'n': 2});
  check(q.runOnce(ok)!.id == 1, 'the oldest due job runs first');
}

void testRetryWaits() {
  final q = fresh(), id = q.add('export', {});
  q.runOnce(fails);
  check(q.get(id)!.state == 'waiting' && q.nextDue() == 2000, 'first wait 2 s');
  check(q.runOnce(fails) == null, 'not before it is due');
  t = 2000;
  q.runOnce(fails);
  check(q.nextDue() == 6000, 'second wait 4 s');
}

void testDeadAfter3() {
  final q = fresh(), id = q.add('export', {});
  for (var i = 0; i < 3; i++) {
    q.runOnce(fails);
    if (q.nextDue() > t) t = q.nextDue();
  }
  check(q.get(id)!.state == 'dead' && q.get(id)!.tries == 3, 'dead after 3 tries');
  check(q.get(id)!.error.contains('partner did not answer'), 'the error is kept');
}

void testSameKeyOneJob() {
  final q = fresh();
  final a = q.add('export', {}, 'asha-1'), b = q.add('export', {}, 'asha-1'), c = q.add('export', {}, 'ravi-1');
  check(a == b && a != c && q.length == 2, 'the same key = the same job');
}

void testSavedToFile() {
  final f = File('${Directory.systemTemp.createTempSync('jobs').path}/jobs.jsonl');
  final q = Jobs(f, () => 0);
  q.add('export', {}, 'k');
  q.runOnce(ok);
  final s = f.readAsStringSync();
  check(s.contains('"state":"done"') && s.trim().split('\n').length == 1, 'the queue is saved as one JSON line per job');
  check(q.counts().length == 1 && q.counts()['done'] == 1, 'counts by state');
}

void main(List<String> a) {
  final tests = <String, void Function()>{
    'test_add_then_run': testAddThenRun,
    'test_oldest_first': testOldestFirst,
    'test_retry_waits': testRetryWaits,
    'test_dead_after_3': testDeadAfter3,
    'test_same_key_one_job': testSameKeyOneJob,
    'test_saved_to_file': testSavedToFile,
  };
  var passed = 0, total = 0;
  for (final e in tests.entries) {
    total++;
    try {
      e.value();
      passed++;
      print('PASS ${e.key}');
    } on Object catch (x) {
      print('FAIL ${e.key}: $x');
    }
  }
  print('passed=$passed');
  print('total=$total');
}
