// Tags store (pull request 1 by Vikram): save tags for any item in data/tags.txt (one line per item: item=tag1,tag2).
import 'dart:io';

String path = 'data/tags.txt';
const limit = 10;

Map<String, List<String>> load() {
  final d = <String, List<String>>{};
  final f = File(path);
  if (!f.existsSync()) return d;
  for (final line in f.readAsLinesSync()) {
    final eq = line.indexOf('=');
    if (eq < 0) continue;
    d[line.substring(0, eq)] = line.substring(eq + 1).split(',').where((t) => t.isNotEmpty).toList();
  }
  return d;
}

void save(Map<String, List<String>> d) {
  File(path).parent.createSync(recursive: true);
  final keys = d.keys.toList()..sort();
  final tmp = File('$path.tmp');
  tmp.writeAsStringSync(keys.map((k) => '$k=${d[k]!.join(',')}\n').join());
  tmp.renameSync(path);
}

String norm(Object? tag) {
  final t = '$tag'.trim().toLowerCase().replaceAll(' ', '-').replaceAll(',', '-');
  return t.length > 30 ? t.substring(0, 30) : t;
}
