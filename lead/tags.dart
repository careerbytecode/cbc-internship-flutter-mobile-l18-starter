// API (pull request 2 by Arjun): addTag, tagsOf, removeTag and find.
import 'tag_store.dart' as ts;

List<String> _sorted(Iterable<String> x) => x.toList()..sort();

List<String> addTag(Object item, String tag) {
  final t = ts.norm(tag);
  if (t.isEmpty) throw ArgumentError('empty tag');
  final d = ts.load();
  final tags = d.putIfAbsent('$item', () => <String>[]);
  if (!tags.contains(t)) {
    if (tags.length >= ts.limit) throw ArgumentError('at most 10 tags');
    tags.add(t);
  }
  ts.save(d);
  return _sorted(tags);
}

List<String> tagsOf(Object item) => _sorted(ts.load()['$item'] ?? const <String>[]);

List<String> removeTag(Object item, String tag) {
  final d = ts.load();
  d['$item']?.remove(ts.norm(tag));
  ts.save(d);
  return _sorted(d['$item'] ?? const <String>[]);
}

List<String> find(String tag) {
  final t = ts.norm(tag);
  return _sorted(ts.load().entries.where((e) => e.value.contains(t)).map((e) => e.key));
}
