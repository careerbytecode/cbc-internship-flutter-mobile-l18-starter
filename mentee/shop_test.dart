// 6 tests for shop.dart, one per mistake. Run: dart run mentee/shop_test.dart
import 'shop.dart';

void check(bool ok, String what) {
  if (!ok) throw StateError(what);
}

void testM1PricesAreNumbers() => check(loadPrices('mentee/prices.csv').values.every((v) => v is double), 'prices are numbers');
void testM2NoCodeNoCrash() => check(pay(100, null) == 100, 'no code = no discount, no crash');
void testM3NewCartEachTime() {
  addItem('x');
  final c = addItem('y');
  check(c.length == 1 && c[0] == 'y', 'a new cart each time');
}
void testM4EveryItemCounted() => check(total(['a', 'b', 'c'], {'a': 1.0, 'b': 2.0, 'c': 4.0}) == 7.0, 'every item counted');
void testM5BadQuantityIsAnError() {
  try {
    qty('two');
  } on ArgumentError {
    return;
  }
  throw StateError("qty('two') should be an error");
}
void testM6MoneyRounded() => check(pay(111.5, 'SAVE10') == 100.35, 'money rounded to 2 decimals');

void main() {
  final tests = <String, void Function()>{
    'test_m1_prices_are_numbers': testM1PricesAreNumbers,
    'test_m2_no_code_no_crash': testM2NoCodeNoCrash,
    'test_m3_new_cart_each_time': testM3NewCartEachTime,
    'test_m4_every_item_counted': testM4EveryItemCounted,
    'test_m5_bad_quantity_is_an_error': testM5BadQuantityIsAnError,
    'test_m6_money_rounded': testM6MoneyRounded,
  };
  var passed = 0;
  for (final e in tests.entries) {
    try {
      e.value();
      passed++;
      print('PASS ${e.key}');
    } on Object catch (x) {
      print('FAIL ${e.key}: $x');
    }
  }
  print('passed=$passed');
  print('total=${tests.length}');
}
