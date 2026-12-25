// Demos of the job queue for the day scripts (Level 13 Architect).
// Usage: dart run tools/jobs_demo.dart SET queue DIR | SET retries | SET idem
import 'dart:io';
import '../lib/core.dart';
import '../lib/jobs.dart';
import '../lib/store.dart';

void main(List<String> a) {
  if (a[1] == 'queue') {
    final set = int.parse(a[0]), dir = a[2];
    for (final n in ['answers.jsonl', 'jobs.jsonl']) {
      final f = File('$dir/$n');
      if (f.existsSync()) f.deleteSync();
    }
    final st = Store('$dir/answers.jsonl');
    for (var k = 0; k < 25; k++) {
      final x = sample(set, k);
      st.add(x, predict(x));
    }
    final q = Jobs(File('$dir/jobs.jsonl'), () => DateTime.now().millisecondsSinceEpoch);
    final ids = [for (var n = 1; n <= 3; n++) q.add('export', {'path': '$dir/exports/export-$n.csv'})];
    print('queued: jobs $ids (the page would answer 202 with the job id at once)');
    var rows = 0;
    for (Job? j; (j = q.runOnce({'export': (p) => rows = exportCsv(st, p['path'] as String)})) != null;) {
      print('  worker ran job ${j!.id} -> ${j.state}');
    }
    print('done=${q.counts()['done'] ?? 0}');
    print('rows=$rows');
    print('jobs_file=$dir/jobs.jsonl');
  } else if (a[1] == 'retries') {
    var t = 0, flakyCalls = 0;
    final q = Jobs(null, () => t);
    final fa = q.add('flaky', {}), fb = q.add('broken', {});
    final waits = <int>{};
    final h = <String, Handler>{
      'flaky': (p) {
        if (++flakyCalls < 3) throw StateError('partner did not answer');
      },
      'broken': (p) => throw ArgumentError('bad file name'),
    };
    for (var i = 0; i < 20; i++) {
      final j = q.runOnce(h);
      if (j == null) {
        final due = q.nextDue();
        if (due < 0) break;
        waits.add((due - t) ~/ 1000);
        t = due;
        continue;
      }
      print('  at ${t ~/ 1000} s: job ${j.id} -> ${j.state}');
    }
    final x = q.get(fa)!, y = q.get(fb)!;
    print('flaky=${x.state}');
    print('flaky_tries=${x.tries}');
    print('broken=${y.state}');
    print('broken_tries=${y.tries}');
    print('waits=${(waits.toList()..sort()).join(', ')}');
    print('error=${y.error}');
  } else {
    final q = Jobs(null, () => DateTime.now().millisecondsSinceEpoch);
    const clicks = ['asha-2026-12-17', 'asha-2026-12-17', 'ravi-2026-12-17', 'asha-2026-12-17', 'ravi-2026-12-17'];
    for (final c in clicks) {
      print('  click $c -> job ${q.add('export', {'who': c.split('-')[0]}, c)}');
    }
    print('clicks=${clicks.length}');
    print('keys=2');
    print('jobs=${q.length}');
  }
}
