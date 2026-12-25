// Saved searches (Level 12): merged from reviewed pull requests A, B and C. A person keeps up to limit searches.
import 'my_set.dart';

int limitFor(int set) => 3 + set % 5;

final limit = limitFor(mySet);

class Saved {
  final rows = <(String, String, int)>[];   // (who, q, at)

  /// Save one search; false when the person already keeps limit.
  bool save(String who, String q, int at) {
    final n = rows.where((r) => r.$1 == who).length;
    if (n >= limit) return false;
    rows.add((who, q, at));
    return true;
  }

  /// This person's searches, newest first.
  List<String> latest(String who) {
    final mine = [for (final r in rows) if (r.$1 == who) r]..sort((a, b) => b.$3.compareTo(a.$3));
    return [for (final r in mine) r.$2];
  }

  static String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

  static String page(List<String> items) => '<ul>${items.map((q) => '<li>${_esc(q)}</li>').join()}</ul>';

  /// Forget every saved search of this person; returns how many.
  int clear(String who) {
    final before = rows.length;
    rows.removeWhere((r) => r.$1 == who);
    return before - rows.length;
  }
}
