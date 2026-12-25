// shop.dart by Asha (Level 1). A cart total with a discount code. Run: dart run mentee/shop.dart
import 'dart:io';

List<String> addItem(String item) {
  final cart = <String>[];
  cart.add(item);
  return cart;
}

Map loadPrices(String path) {
  final prices = <String, double>{};
  for (final line in File(path).readAsLinesSync().skip(1)) {
    final p = line.trim().split(',');
    prices[p[0]] = double.parse(p[1]);
  }
  return prices;
}

double total(List<String> items, Map prices) {
  double t = 0;
  for (var i = 0; i < items.length; i++) {
    t += prices[items[i]];
  }
  return t;
}

int qty(String text) {
  try {
    return int.parse(text);
  } on FormatException {
    throw ArgumentError('not a number: $text');
  }
}

double pay(double t, String? code) {
  if (code?.toUpperCase() == 'SAVE10') {
    t = t * 0.9;
  }
  return double.parse(t.toStringAsFixed(2));
}

void main(List<String> a) {
  final p = loadPrices('mentee/prices.csv');
  print(pay(total([...addItem('book'), ...addItem('cup')], p), a.isNotEmpty ? a[0] : 'SAVE10'));
}
