// Strict JSON (lib/strict_json.dart, Level 11 Guardian): jsonDecode() quietly keeps the LAST of two equal keys, so
// {"staff":"Anu", ..., "staff":"Bala"} means Bala here but may mean Anu to a proxy or a log reader in front of the app.
// strictDecode() refuses a body with a duplicate key (FormatException = 400), then decodes it as usual.
import 'dart:convert';

Object? strictDecode(String text) {
  final v = jsonDecode(text);   // a broken body fails here first
  var i = 0;
  void ws() { while (i < text.length && ' \t\r\n'.contains(text[i])) { i++; } }
  String str() {
    final b = StringBuffer(); i++;   // the opening quote
    while (text[i] != '"') {
      if (text[i] == '\\') { b.write(text.substring(i, i + 2)); i += 2; } else { b.write(text[i]); i++; }
    }
    i++;
    return jsonDecode('"$b"') as String;
  }
  void value() {
    ws();
    if (text[i] == '{') {
      i++; final seen = <String>{}; ws();
      if (text[i] == '}') { i++; return; }
      while (true) {
        ws(); final k = str();
        if (!seen.add(k)) throw FormatException('duplicate key $k');
        ws(); i++; value(); ws();   // the colon, then the value
        if (text[i++] == '}') return;
      }
    } else if (text[i] == '[') {
      i++; ws();
      if (text[i] == ']') { i++; return; }
      while (true) { value(); ws(); if (text[i++] == ']') return; }
    } else if (text[i] == '"') {
      str();
    } else {
      while (i < text.length && !',}] \t\r\n'.contains(text[i])) { i++; }
    }
  }
  value();
  return v;
}
