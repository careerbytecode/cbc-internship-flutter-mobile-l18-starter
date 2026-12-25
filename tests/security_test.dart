// Level 11 Guardian: 6 tests for the security work (headers, duplicate keys, lockout, strangers, HTML, CSV). Run: python tools/run_tests.py
import 'dart:convert';
import 'dart:io';
import '../lib/auth.dart';
import '../lib/core.dart';
import '../lib/f_export.dart';
import '../lib/web.dart' as web;

final key = ['security', 'test', 'only'].join('-');   // a practice key, only for this run
var mySet = 1;
late String base;

void check(bool ok, String what) {
  if (!ok) throw StateError(what);
}

Future<(int, String, HttpHeaders)> send(String method, String path, {String? body, String? apiKey}) async {
  final c = HttpClient();
  try {
    final rq = await c.openUrl(method, Uri.parse('$base$path'));
    if (apiKey != null) rq.headers.set('X-API-Key', apiKey);
    if (body != null) rq.write(body);
    final rs = await rq.close();
    return (rs.statusCode, await utf8.decodeStream(rs), rs.headers);
  } finally {
    c.close();
  }
}

/// One app with 5 answers (the lockout test runs last: it locks this address out).
Future<void> start() async {
  final d = Directory('data/sectest');
  if (d.existsSync()) d.deleteSync(recursive: true);
  final s = await web.start(0, sha256Hex(key), 100000, d.path);
  base = 'http://127.0.0.1:${s.port}';
  for (var k = 0, saved = 0; saved < 5 && k < 900; k++) {
    if ((await send('POST', '/api/predict', body: jsonEncode(sample(mySet, k)), apiKey: key)).$1 == 200) saved++;
  }
}

Future<void> headersOnEveryAnswer() async {
  for (final p in ['/', '/api/stats', '/nothing-here']) {
    final h = (await send('GET', p)).$3;
    for (final n in ['X-Frame-Options', 'Content-Security-Policy', 'Referrer-Policy', 'Permissions-Policy', 'Strict-Transport-Security']) {
      check(h.value(n) != null, '$n missing on $p');
    }
  }
  check((await send('GET', '/api/stats')).$3.value('Cache-Control') == 'no-store', 'API answers must not be cached');
}

Future<void> duplicateKeysRefused() async {
  final one = jsonEncode(sample(mySet, 0));
  final twice = '${one.substring(0, one.length - 1)},${one.substring(1)}';   // every key twice
  check((await send('POST', '/api/predict', body: twice, apiKey: key)).$1 == 400, 'a body with a key twice gets 400');
}

Future<void> strangersSeeNoInputs() async {
  check(!(await send('GET', '/api/search?limit=5')).$2.contains('"input"'), 'search shows inputs to a stranger');
  check(!(await send('GET', '/api/answer?id=1')).$2.contains('"input"'), 'one answer shows its input to a stranger');
  check((await send('GET', '/api/answer?id=1', apiKey: key)).$2.contains('"input"'), 'your key still shows the input');
}

Future<void> typedHtmlIsEscaped() async {
  const bad = '<script>alert(1)</script>';
  final page = (await send('GET', '/check?${fields.keys.first}=${Uri.encodeQueryComponent(bad)}')).$2;
  check(!page.contains(bad) && !(await send('GET', '/')).$2.contains('<script>alert'), 'typed HTML comes back as text');
}

Future<void> csvCellsCannotRun() async {
  for (final f in ['=1+1', '+1', '-1', '@SUM(A1)']) {
    check(cell(f).startsWith("'") || cell(f).startsWith('"\''), 'the cell $f could run in a spreadsheet');
  }
}

Future<void> wrongKeysLockOut() async {
  final got = [for (var i = 0; i < 11; i++) (await send('GET', '/api/recent', apiKey: 'wrong-$i')).$1];
  check(got[9] == 401 && got[10] == 429 && (await send('GET', '/api/recent', apiKey: key)).$1 == 429, '10 wrong keys = 401, then this address waits (429)');
}

Future<void> main(List<String> a) async {
  mySet = int.parse(a[0]);
  await start();
  final tests = <(String, Future<void> Function())>[
    ('security headers on every answer', headersOnEveryAnswer), ('duplicate keys refused', duplicateKeysRefused),
    ('strangers see no inputs', strangersSeeNoInputs), ('typed HTML is escaped', typedHtmlIsEscaped),
    ('CSV cells cannot run', csvCellsCannotRun), ('wrong keys lock out', wrongKeysLockOut),
  ];
  var passed = 0;
  for (final (name, t) in tests) {
    var ok = true; var why = '';
    try { await t(); } catch (e) { ok = false; why = ': $e'; }
    if (ok) passed++;
    print('${ok ? 'PASS' : 'FAIL'} $name$why');
  }
  print('passed=$passed');
  print('total=${tests.length}');
  exit(0);
}
