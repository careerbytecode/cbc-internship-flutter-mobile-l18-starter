// F7 Try other values (Level 15 Innovator, your own idea): POST /api/whatif with the API key and {"input": {...}, "field": "name"}
// answers what your app would say if that ONE field had other values real people used (from your set's samples).
// Without "field" it ranks every field by how often it changes the answer. "limit" = 3 to 10 values (default 5).
import 'dart:convert';
import 'check.dart';
import 'core.dart';
import 'feature.dart';
import 'my_set.dart';
import 'store.dart';
import 'strict_json.dart';

final whatIf = Feature('POST', '/api/whatif', true, 'Try other values: what the answer would be if one field changed', _handle);

/// n other values of one field, spread out, never the one you have: a choice field tries its other choices, a number field
/// the values real people used (your set's samples).
List<Object> valuesFor(String field, int set, int n, Object? base) {
  final choices = fields[field]!['choices'];
  final seen = <Object>[];
  if (choices is List) {
    for (final v in choices) {
      if (v != base) seen.add(v as Object);
    }
  } else {
    for (var k = 0; k < 60; k++) {
      final v = sample(set, k)[field];
      if (v != null && v != base && !seen.contains(v)) seen.add(v);
    }
    seen.sort((a, b) => (a as num).compareTo(b as num));
  }
  if (seen.length <= n) return seen;
  return [for (var i = 0; i < n; i++) seen[(i * (seen.length - 1) / (n - 1)).round()]];
}

/// The tries for one field: [{value, answer, changed}], the answers that change first. changed = another label.
List<Map<String, Object>> whatif(Map<String, Object> x, String field, int set, int n) {
  final base = predict(x)['label'];
  final changed = <Map<String, Object>>[], same = <Map<String, Object>>[];
  for (final v in valuesFor(field, set, n, x[field])) {
    final o = predict({...x, field: v});
    final c = o['label'] != base;
    (c ? changed : same).add({'value': v, 'answer': o, 'changed': c});
  }
  return [...changed, ...same];
}

/// Every field with how often it changes the answer, the field that matters most first.
List<Map<String, Object>> explain(Map<String, Object> x, int set, int n) {
  final order = fields.keys.toList();
  final rank = [
    for (final f in order)
      () {
        final t = whatif(x, f, set, n);
        return <String, Object>{'field': f, 'changes': t.where((m) => m['changed'] == true).length, 'tries': t.length};
      }()
  ];
  rank.sort((a, b) {
    final c = (b['changes'] as int).compareTo(a['changes'] as int);
    return c != 0 ? c : order.indexOf(a['field'] as String).compareTo(order.indexOf(b['field'] as String));
  });
  return rank;
}

Future<Reply> _handle(Store store, Map<String, String> query, List<int> body) async {
  Object? raw;
  try {
    raw = strictDecode(utf8.decode(body));
  } on FormatException {
    return reply(400, {'error': 'the body is not JSON'});
  }
  if (raw is! Map) return reply(400, {'error': 'send a JSON object with input and field'});
  final (clean, errs) = validate(raw['input'], fields);
  if (errs.isNotEmpty) return reply(400, {'error': 'bad input', 'errors': errs});
  final limit = raw.containsKey('limit') ? raw['limit'] : 5;
  if (limit is! int || limit < 3 || limit > 10) return reply(400, {'error': 'limit must be a whole number from 3 to 10'});
  final field = raw['field'];
  if (field == null) return reply(200, {'rank': explain(clean, mySet, limit)});
  if (field is! String || !fields.containsKey(field)) return reply(400, {'error': 'field must be one of ${fields.keys.join(', ')}'});
  return reply(200, {'field': field, 'answer': predict(clean), 'tries': whatif(clean, field, mySet, limit)});
}
