// Saved searches tests (Level 12 Reviewer). Run: python tools/run_tests.py
import '../lib/saved.dart';

void check(bool ok, String what) {
  if (!ok) throw StateError(what);
}

void testSaveOne() {
  check(Saved().save('asha', 'price of rice', 1), 'one search is saved');
}

void testSaveCounts() {
  final s = Saved()..save('asha', 'a', 1)..save('asha', 'b', 2); check(s.rows.length == 2, '2 searches kept');
}

void testTwoLists() {
  check(!identical(Saved(), Saved()), 'every list is its own');
}

void testLatestNewestFirst() {
  final s = Saved()..save('asha', 'old', 1)..save('asha', 'new', 2); check(s.latest('asha').first == 'new', 'newest first');
}

void testPageLists() {
  check(Saved.page(['tea']).contains('<li>tea</li>'), 'the page lists the search');
}

void testClear() {
  final s = Saved()..save('asha', 'a', 1); check(s.clear('asha') == 1, 'clear says how many');
}

void testEdgeLimit() {
  final s = Saved(); for (var k = 0; k < limit; k++) { check(s.save('ravi', 'q$k', k), 'save $k'); } check(!s.save('ravi', 'one too many', 99), 'limit + 1 is refused');
}

void testEdgeTypedName() {
  final s = Saved(); for (var k = 0; k <= limit; k++) { s.rows.add(('anna', 'q$k', k)); } check(s.save('ann', 'tea', 99), 'Ann is not Anna');
}

void testEdgePeopleApart() {
  final s = Saved()..save('asha', 'mine', 1)..save('ravi', 'his', 2); check(s.latest('asha').join(',') == 'mine', 'only my searches');
}

void testEdgeEscape() {
  check(!Saved.page(['<script>alert(1)</script>']).contains('<script>'), 'typed HTML is shown as text');
}

void testEdgeClearOnlyMine() {
  final s = Saved()..save('asha', 'a', 1)..save('ravi', 'b', 2); s.clear('asha'); check(s.latest('ravi').join(',') == 'b', 'clear keeps other people');
}

void testLimitRule() {
  for (var s = 1; s <= 20; s++) { check(limitFor(s) == 3 + s % 5, 'limit rule for set $s'); }   // added after the mutation test
}

void main(List<String> a) {
  final tests = <String, void Function()>{
    'test_save_one': testSaveOne,
    'test_save_counts': testSaveCounts,
    'test_two_lists': testTwoLists,
    'test_latest_newest_first': testLatestNewestFirst,
    'test_page_lists': testPageLists,
    'test_clear': testClear,
    'test_edge_limit': testEdgeLimit,
    'test_edge_typed_name': testEdgeTypedName,
    'test_edge_people_apart': testEdgePeopleApart,
    'test_edge_escape': testEdgeEscape,
    'test_edge_clear_only_mine': testEdgeClearOnlyMine,
    'test_limit_rule': testLimitRule,
  };
  final only = a.skip(1).toSet();
  var passed = 0, total = 0;
  for (final t in tests.entries) {
    if (only.isNotEmpty && !only.contains(t.key)) continue;
    total++;
    try {
      t.value();
      passed++;
      print('PASS ${t.key}');
    } on Object catch (e) {
      print('FAIL ${t.key}: $e');
    }
  }
  print('passed=$passed');
  print('total=$total');
}
