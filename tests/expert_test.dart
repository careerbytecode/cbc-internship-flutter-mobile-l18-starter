// Edge tests (Level 16 Expert): one test per bug kind in tools/expert.py, right at the edge where bugs hide. Run: python tools/run_tests.py
import 'dart:io';
import '../lib/auth.dart';
import '../lib/check.dart';
import '../lib/core.dart';
import '../lib/store.dart';

void check(bool ok, String what) {
  if (!ok) throw StateError(what);
}

List<String> errs(Map<String, Object> x) => validate(x, fields).$2;

void testTypedSpaceIsOk() => check(errs({'staff': ' ${staff[0]} ', 'day': days[0], 'time': times[0]}).isEmpty, 'a choice typed with spaces is fine');
void testUnknownFieldIsRefused() =>
    check(errs({'staff': staff[0], 'day': days[0], 'time': times[0], 'colour': 'red'}).contains('unknown field(s): colour'), 'one unknown field is refused');

void testLimitIsExact() {
  final rl = RateLimit(3, 60000);
  check(rl.allow('a', 0) && rl.allow('a', 1) && rl.allow('a', 2), '3 calls are allowed');
  check(!rl.allow('a', 3), 'the 4th call in the minute waits');
}

void testLimitWindowIsAMinute() {
  final rl = RateLimit(3, 60000);
  for (var i = 0; i < 3; i++) {
    rl.allow('a', 0);
  }
  check(!rl.allow('a', 59999), 'still waiting just before a minute');
  check(rl.allow('a', 60000), 'free again after a minute');
}

void testRecentIsNewestFirst() {
  final st = Store('${Directory.systemTemp.createTempSync('expert').path}/answers.jsonl');
  for (var i = 0; i < 3; i++) {
    st.add({'staff': staff[0], 'day': days[0], 'time': times[i]}, {'label': 'free'});
  }
  final r = st.recent(2);
  check(r[0]['id'] == 3 && r[1]['id'] == 2, 'recent = the newest first');
}

void testEmptyIsMissing() => check(errs({'staff': '', 'day': days[0], 'time': times[0]}).contains('staff: missing'), 'an empty text is missing');

void main(List<String> a) {
  final tests = <String, void Function()>{
    'test_typed_space_is_ok': testTypedSpaceIsOk,
    'test_unknown_field_is_refused': testUnknownFieldIsRefused,
    'test_limit_is_exact': testLimitIsExact,
    'test_limit_window_is_a_minute': testLimitWindowIsAMinute,
    'test_recent_is_newest_first': testRecentIsNewestFirst,
    'test_empty_is_missing': testEmptyIsMissing,
  };
  var passed = 0;
  for (final e in tests.entries) {
    try {
      e.value();
      passed++;
      print('PASS ${e.key}');
    } on Object catch (x) {
      print('FAIL ${e.key}: $x');
    }
  }
  print('passed=$passed');
  print('total=${tests.length}');
}
