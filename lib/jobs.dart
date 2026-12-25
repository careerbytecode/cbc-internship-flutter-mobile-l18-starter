// Slow work goes to a queue (lib/jobs.dart, Level 13 Architect). A job waits in data/jobs.jsonl; a worker runs it later, so
// the person never waits. A failed job is tried again after 2, 4 and 8 seconds; after 3 failed tries it is 'dead' and a
// person looks at it. The same idempotency key twice = one job (a double click never makes two exports).
import 'dart:convert';
import 'dart:io';
import 'f_export.dart' show cell;
import 'store.dart';

const maxTries = 3;

class Job {
  final int id;
  final String kind;
  final Map<String, Object?> payload;
  final String? key;
  String state = 'waiting';
  int tries = 0;
  int runAt;
  String error = '';
  Job(this.id, this.kind, this.payload, this.key, this.runAt);
  Map<String, Object?> row() => {'id': id, 'kind': kind, 'payload': payload, 'key': key ?? '', 'state': state, 'tries': tries, 'run_at': runAt, 'error': error};
}

typedef Handler = void Function(Map<String, Object?> payload);

class Jobs {
  final _jobs = <Job>[];
  final File? file;          // null = only in memory (the tests)
  final int Function() clock; // milliseconds; the tests use a pretend clock

  Jobs(this.file, this.clock);

  /// Queue one job; returns its id. The same key again returns the first job's id.
  int add(String kind, Map<String, Object?> payload, [String? key]) {
    if (key != null) {
      for (final j in _jobs) {
        if (j.key == key) return j.id;
      }
    }
    final j = Job(_jobs.length + 1, kind, payload, key, clock());
    _jobs.add(j);
    _save();
    return j.id;
  }

  /// Run the oldest job that is due. Returns it (with its new state), or null when nothing is due.
  Job? runOnce(Map<String, Handler> handlers) {
    Job? due;
    for (final j in _jobs) {
      if (j.state == 'waiting' && j.runAt <= clock() && (due == null || j.runAt < due.runAt)) due = j;
    }
    if (due == null) return null;
    try {
      handlers[due.kind]!(due.payload);
      due.tries++;
      due.state = 'done';
    } catch (e) {   // the job failed: try again later, or give up after maxTries
      due.tries++;
      due.state = due.tries >= maxTries ? 'dead' : 'waiting';
      due.runAt = clock() + (1 << due.tries) * 1000;
      final msg = '$e';
      due.error = msg.length > 200 ? msg.substring(0, 200) : msg;
    }
    _save();
    return due;
  }

  /// The earliest time a waiting job is due, or -1 when none waits.
  int nextDue() {
    var t = -1;
    for (final j in _jobs) {
      if (j.state == 'waiting' && (t < 0 || j.runAt < t)) t = j.runAt;
    }
    return t;
  }

  Map<String, int> counts() {
    final c = <String, int>{};
    for (final j in _jobs) {
      c[j.state] = (c[j.state] ?? 0) + 1;
    }
    return c;
  }

  Job? get(int id) => id >= 1 && id <= _jobs.length ? _jobs[id - 1] : null;

  int get length => _jobs.length;

  void _save() {
    final f = file;
    if (f == null) return;
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(_jobs.map((j) => '${jsonEncode(j.row())}\n').join());
  }
}

/// The export job: every saved answer to a CSV file (the slow part of F1 Export, done by the worker). Returns the rows.
int exportCsv(Store store, String path) {
  final rows = store.recent(1 << 30).reversed.toList();
  final b = StringBuffer('id,label,input\n');
  for (final r in rows) {
    b.write('${r['id']},${cell((r['output'] as Map)['label'])},${cell(jsonEncode(r['input']))}\n');
  }
  final f = File(path);
  f.parent.createSync(recursive: true);
  f.writeAsStringSync(b.toString());
  return rows.length;
}
