import '../models/menu_item.dart';
import 'demo_data.dart';

/// Source of the menu. The demo uses local sample data; a Firestore
/// implementation can replace it without touching the screens.
abstract class MenuRepository {
  List<MenuItem> get allItems;
  List<MenuItem> byCategory(MenuCategory? category);
  List<MenuItem> get popular;
}

class DemoRepository implements MenuRepository {
  @override
  List<MenuItem> get allItems => DemoData.items;

  @override
  List<MenuItem> byCategory(MenuCategory? category) =>
      category == null ? DemoData.items : DemoData.items.where((i) => i.category == category).toList(growable: false);

  @override
  List<MenuItem> get popular => DemoData.items.where((i) => i.popular).toList(growable: false);
}
