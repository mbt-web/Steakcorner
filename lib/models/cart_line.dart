import 'menu_item.dart';

class CartLine {
  CartLine(this.item, {this.doneness, this.qty = 1});

  final MenuItem item;

  /// e.g. "Medium rare" for steaks; null for sides and drinks.
  final String? doneness;
  int qty;

  /// Same dish with a different doneness is a separate line.
  String get key => keyFor(item, doneness);

  int get total => item.price * qty;

  static String keyFor(MenuItem item, String? doneness) => '${item.id}|${doneness ?? ''}';
}
