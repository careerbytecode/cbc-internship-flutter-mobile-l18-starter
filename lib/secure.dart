// Security layer (lib/secure.dart, Level 11 Guardian): security headers on every answer, a wrong-key lockout (10 wrong API
// keys from one address in a minute = that address waits) and no inputs for strangers (public routes leave out what people
// typed unless the caller sends the right key). lib/web.dart and lib/v2.dart call it; tools/harden.py makes those edits.
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'auth.dart';
import 'feature.dart';

const wrongMax = 10;
final _windowMs = int.parse(Platform.environment['LOCKOUT_MS'] ?? '60000');
final _trustProxy = Platform.environment['TRUST_PROXY'] == '1';   // behind a host's proxy: the caller is in X-Forwarded-For
final _wrong = <String, Queue<int>>{};

/// 5 headers on every answer, and API answers are never cached.
void secureHeaders(HttpRequest req) {
  req.response.headers
    ..set('X-Frame-Options', 'DENY')
    ..set('Content-Security-Policy', "default-src 'self'; script-src 'self' 'unsafe-inline'; frame-ancestors 'none'")
    ..set('Referrer-Policy', 'no-referrer')
    ..set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()')
    ..set('Strict-Transport-Security', 'max-age=31536000');
  if (req.uri.path.startsWith('/api/')) req.response.headers.set('Cache-Control', 'no-store');
}

/// Who is calling: the first X-Forwarded-For address behind a trusted proxy, else the connection's address.
String _who(HttpRequest req) {
  final f = _trustProxy ? req.headers.value('X-Forwarded-For') : null;
  final a = f != null && f.trim().isNotEmpty ? f.split(',').first.trim() : (req.connectionInfo?.remoteAddress.address ?? '?');
  return '${req.connectionInfo?.localPort}|$a';   // one count per server and address
}

/// null = go on; a 429 reply = this address sent too many wrong keys in the last minute.
Reply? gate(HttpRequest req, String keyHash) {
  final key = req.headers.value('X-API-Key');
  if (key == null || !req.uri.path.startsWith('/api/')) return null;
  final now = DateTime.now().millisecondsSinceEpoch;
  final q = _wrong.putIfAbsent(_who(req), () => Queue<int>());
  while (q.isNotEmpty && now - q.first > _windowMs) { q.removeFirst(); }
  if (q.length >= wrongMax) return reply(429, {'error': 'too many wrong keys from your address: wait a minute'});
  if (!keyOk(key, keyHash)) q.addLast(now);
  return null;
}

/// Copies of the answers without what people typed (the public page shows id and label only).
List<Map<String, dynamic>> noInputs(List<Map<String, dynamic>> rows) => [for (final r in rows) Map<String, dynamic>.from(r)..remove('input')];

/// A public route answers a stranger (no right key) without the inputs in its results.
Reply forStrangers(Feature f, HttpRequest req, String keyHash, Reply r) {
  if (f.needKey || keyOk(req.headers.value('X-API-Key'), keyHash) || !r.$2.startsWith('application/json') || !r.$3.contains('"input"')) return r;
  final m = Map<String, dynamic>.from(jsonDecode(r.$3) as Map);
  m.remove('input');   // GET /api/answer: one answer
  if (m['results'] is List) m['results'] = noInputs([for (final x in m['results'] as List) Map<String, dynamic>.from(x as Map)]);
  return (r.$1, r.$2, jsonEncode(m));
}
