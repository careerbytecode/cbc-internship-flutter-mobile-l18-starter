// 6 tag tests (written by Asha, Level 17 team project). Run: python day-08/merge.py
import 'dart:io';
import '../lib/tag_store.dart' as ts;
import '../lib/tags.dart';

var passed = 0;
var total = 0;

void test(String name, void Function() body) {
  total++;
  final old = ts.path;
  try {
    ts.path = '${Directory.systemTemp.createTempSync('tags').path}/tags.txt';
    body();
    passed++;
    print('PASS $name');
  } catch (e) {
    print('FAIL $name: $e');
  } finally {
    ts.path = old;
  }
}

void eq(Object got, Object want) {
  if ('$got' != '$want') throw StateError('got $got, want $want');
}

void raises(void Function() body) {
  try {
    body();
  } on ArgumentError {
    return;
  }
  throw StateError('no ArgumentError');
}

void main(List<String> args) {
  test('add and read', () { eq(addTag(1, 'Urgent'), ['urgent']); eq(tagsOf(1), ['urgent']); });
  test('same tag in any case', () { addTag(1, 'Python'); addTag(1, 'python '); eq(tagsOf(1), ['python']); });
  test('find', () { addTag(1, 'red'); addTag(2, 'red'); addTag(3, 'blue'); eq(find('RED'), ['1', '2']); });
  test('remove', () { addTag(1, 'a'); addTag(1, 'b'); eq(removeTag(1, 'A'), ['b']); eq(removeTag(9, 'x'), []); });
  test('limit', () { for (var i = 0; i < 10; i++) { addTag(1, 't$i'); } raises(() => addTag(1, 'one-more')); });
  test('empty tag', () => raises(() => addTag(1, '   ')));
  print('passed=$passed');
  print('total=$total');
}
