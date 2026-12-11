import 'package:flutter/foundation.dart';

enum MenuCategory { steak, sides, drinks, bundles }

extension MenuCategoryLabel on MenuCategory {
  String get label {
    switch (this) {
      case MenuCategory.steak:
        return 'Steak';
      case MenuCategory.sides:
        return 'Sides';
      case MenuCategory.drinks:
        return 'Drinks';
      case MenuCategory.bundles:
        return 'Bundles';
    }
  }
}

/// How a steak is cooked. Chosen on the dish sheet.
const List<String> kDoneness = ['Rare', 'Medium rare', 'Medium', 'Medium well', 'Well done'];

@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    this.popular = false,
    this.hasDoneness = false,
    this.calories,
  });

  final String id;
  final String name;
  final String description;

  /// Price in whole pesos (sample prices for the demo).
  final int price;
  final MenuCategory category;

  /// Asset path of the dish photo.
  final String image;
  final bool popular;

  /// Steaks ask the customer how they want it cooked.
  final bool hasDoneness;
  final int? calories;
}
