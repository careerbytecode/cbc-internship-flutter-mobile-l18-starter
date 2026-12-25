# Dart sources of the Level 12 practice pull requests (read by tools/prs.py).
MYSET = '''// Your set number (my_set.txt), so every intern's practice limit differs.
import 'dart:io';

final mySet = int.tryParse(File('my_set.txt').existsSync() ? File('my_set.txt').readAsStringSync().trim() : '') ?? 1;
'''
HEAD_A = '''// Saved searches: a person keeps up to limit searches.
import 'my_set.dart';

int limitFor(int set) => 3 + set % 5;

final limit = limitFor(mySet);

class Saved {
  final rows = <(String, String, int)>[];   // (who, q, at)
'''
SAVE_BAD = '''
  /// Save one search; false when the person already keeps limit.
  bool save(String who, String q, int at) {
    final n = rows.where((r) => r.$1.startsWith(who)).length;
    if (n > limit) return false;
    rows.add((who, q, at));
    return true;
  }
'''
SAVE_OK = SAVE_BAD.replace("r.$1.startsWith(who)", "r.$1 == who").replace("n > limit", "n >= limit")
LIST_BAD = '''
  /// This person's searches, newest first.
  List<String> latest(String who) {
    final all = [...rows]..sort((a, b) => b.$3.compareTo(a.$3));
    return [for (final r in all) r.$2];
  }

  static String page(List<String> items) => '<ul>${items.map((q) => '<li>$q</li>').join()}</ul>';
'''
LIST_OK = '''
  /// This person's searches, newest first.
  List<String> latest(String who) {
    final mine = [for (final r in rows) if (r.$1 == who) r]..sort((a, b) => b.$3.compareTo(a.$3));
    return [for (final r in mine) r.$2];
  }

  static String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

  static String page(List<String> items) => '<ul>${items.map((q) => '<li>${_esc(q)}</li>').join()}</ul>';
'''
CLEAR_NIT = '''
  /// Forget every saved search of this person; returns how many.
  int clear(String who) {
    final x = rows.length;
    rows.removeWhere((r) => r.$1 == who);
    return x - rows.length;
  }
'''
CLEAR_OK = CLEAR_NIT.replace("final x = ", "final before = ").replace("return x - ", "return before - ")
END = "}\n"
EXPORT_D = '''// Export a person's saved searches to a CSV file.
import 'dart:io';
import 'saved.dart';

class ExportSaved {
  static int exportCsv(Saved saved, String who, String path) {
    var rows = <String>[];
    try {
      rows = saved.latest(who);
    } catch (e) {
    }
    print('exporting ${rows.length}');
    final out = File(path).openWrite();
    for (final q in rows) {
      out.write('$q,$who\\n');
    }
    return rows.length;
  }
}
'''
TESTS = {
    "test_save_one": "check(Saved().save('asha', 'price of rice', 1), 'one search is saved');",
    "test_save_counts": "final s = Saved()..save('asha', 'a', 1)..save('asha', 'b', 2); check(s.rows.length == 2, '2 searches kept');",
    "test_two_lists": "check(!identical(Saved(), Saved()), 'every list is its own');",
    "test_latest_newest_first": "final s = Saved()..save('asha', 'old', 1)..save('asha', 'new', 2); check(s.latest('asha').first == 'new', 'newest first');",
    "test_page_lists": "check(Saved.page(['tea']).contains('<li>tea</li>'), 'the page lists the search');",
    "test_clear": "final s = Saved()..save('asha', 'a', 1); check(s.clear('asha') == 1, 'clear says how many');",
    "test_edge_limit": "final s = Saved(); for (var k = 0; k < limit; k++) { check(s.save('ravi', 'q$k', k), 'save $k'); } check(!s.save('ravi', 'one too many', 99), 'limit + 1 is refused');",
    "test_edge_typed_name": "final s = Saved(); for (var k = 0; k <= limit; k++) { s.rows.add(('anna', 'q$k', k)); } check(s.save('ann', 'tea', 99), 'Ann is not Anna');",
    "test_edge_people_apart": "final s = Saved()..save('asha', 'mine', 1)..save('ravi', 'his', 2); check(s.latest('asha').join(',') == 'mine', 'only my searches');",
    "test_edge_escape": "check(!Saved.page(['<script>alert(1)</script>']).contains('<script>'), 'typed HTML is shown as text');",
    "test_edge_clear_only_mine": "final s = Saved()..save('asha', 'a', 1)..save('ravi', 'b', 2); s.clear('asha'); check(s.latest('ravi').join(',') == 'b', 'clear keeps other people');",
    "test_limit_rule": "for (var s = 1; s <= 20; s++) { check(limitFor(s) == 3 + s % 5, 'limit rule for set $s'); }   // added after the mutation test",
}


def _camel(n):
    a = n.split("_"); return a[0] + "".join(x.capitalize() for x in a[1:])


def test_file(names):
    fns = "".join(f"\nvoid {_camel(n)}() {{\n  {TESTS[n]}\n}}\n" for n in names)
    table = "".join(f"    '{n}': {_camel(n)},\n" for n in names)
    return f'''// Saved searches tests (Level 12 Reviewer). Run: python tools/run_tests.py
import '../lib/saved.dart';

void check(bool ok, String what) {{
  if (!ok) throw StateError(what);
}}
{fns}
void main(List<String> a) {{
  final tests = <String, void Function()>{{
{table}  }};
  final only = a.skip(1).toSet();
  var passed = 0, total = 0;
  for (final t in tests.entries) {{
    if (only.isNotEmpty && !only.contains(t.key)) continue;
    total++;
    try {{
      t.value();
      passed++;
      print('PASS ${{t.key}}');
    }} on Object catch (e) {{
      print('FAIL ${{t.key}}: $e');
    }}
  }}
  print('passed=$passed');
  print('total=$total');
}}
'''
