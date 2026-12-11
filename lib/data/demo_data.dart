import '../models/menu_item.dart';

/// Sample menu for the demo. Names and photos come from the Steak Corner
/// mobile UI design; peso prices are placeholders to confirm with the owner.
class DemoData {
  DemoData._();

  static const String storeName = 'Steak Corner';
  static const String storeBranch = 'White Plains – Katipunan';
  static const String storeAddress = 'Katipunan Ave. cor. White Plains, Quezon City';
  static const String storeHours = '10AM – 10PM daily';

  static const List<MenuItem> items = [
    // Steaks
    MenuItem(
      id: 's1',
      name: 'Steakhouse Steak',
      description: 'Flame-grilled sirloin, garlic butter, a side of steakhouse fries.',
      price: 349,
      category: MenuCategory.steak,
      image: 'assets/food/steakhouse_steak.jpg',
      popular: true,
      hasDoneness: true,
      calories: 650,
    ),
    MenuItem(
      id: 's2',
      name: 'Ribeye',
      description: 'Our bestseller. Seared on the 1200° grill, basted, served with mash.',
      price: 399,
      category: MenuCategory.steak,
      image: 'assets/food/ribeye.jpg',
      popular: true,
      hasDoneness: true,
      calories: 780,
    ),
    MenuItem(
      id: 's3',
      name: 'Steak & Shrimp',
      description: 'Sliced steak with garlic butter shrimp.',
      price: 379,
      category: MenuCategory.steak,
      image: 'assets/food/steak_shrimp.jpg',
      hasDoneness: true,
      calories: 720,
    ),
    MenuItem(
      id: 's4',
      name: 'T-Bone Steak',
      description: 'Strip and tenderloin on the bone, grilled to order.',
      price: 389,
      category: MenuCategory.steak,
      image: 'assets/food/tbone.jpg',
      hasDoneness: true,
      calories: 820,
    ),
    MenuItem(
      id: 's5',
      name: 'Steak & Chicken',
      description: 'Steak strips and grilled chicken with green beans.',
      price: 329,
      category: MenuCategory.steak,
      image: 'assets/food/steak_chicken.jpg',
      popular: true,
      hasDoneness: true,
      calories: 690,
    ),
    // Sides
    MenuItem(
      id: 'sd1',
      name: 'Steakhouse Fries',
      description: 'Hand-cut, sea salt.',
      price: 99,
      category: MenuCategory.sides,
      image: 'assets/food/fries.jpg',
      popular: true,
      calories: 380,
    ),
    MenuItem(
      id: 'sd2',
      name: 'Rib Eye Bites',
      description: 'Bite-size ribeye, garlic butter.',
      price: 149,
      category: MenuCategory.sides,
      image: 'assets/food/ribeye_bites.jpg',
      calories: 320,
    ),
    MenuItem(
      id: 'sd3',
      name: 'T-Bone Bites',
      description: 'Sliced T-bone tips off the grill.',
      price: 149,
      category: MenuCategory.sides,
      image: 'assets/food/tbone_bites.jpg',
      calories: 280,
    ),
    MenuItem(
      id: 'sd4',
      name: 'Mashed Potatoes',
      description: 'Creamy mash with gravy.',
      price: 89,
      category: MenuCategory.sides,
      image: 'assets/food/mashed_potatoes.jpg',
      calories: 240,
    ),
    MenuItem(
      id: 'sd5',
      name: 'Garlic Green Beans',
      description: 'Sautéed with garlic and lemon.',
      price: 89,
      category: MenuCategory.sides,
      image: 'assets/food/green_beans.jpg',
      calories: 110,
    ),
    // Drinks
    MenuItem(
      id: 'd1',
      name: 'Iced Tea',
      description: 'Brewed fresh daily.',
      price: 59,
      category: MenuCategory.drinks,
      image: 'assets/food/iced_tea.jpg',
      calories: 120,
    ),
    MenuItem(
      id: 'd2',
      name: 'Fountain Soda',
      description: 'Bottomless with dine in.',
      price: 59,
      category: MenuCategory.drinks,
      image: 'assets/food/fountain_soda.jpg',
      calories: 180,
    ),
    MenuItem(
      id: 'd3',
      name: 'Premium Lemonade',
      description: 'Classic or strawberry.',
      price: 89,
      category: MenuCategory.drinks,
      image: 'assets/food/premium_lemonade.jpg',
      calories: 160,
    ),
    MenuItem(
      id: 'd4',
      name: 'Bottled Water',
      description: 'Ice cold.',
      price: 35,
      category: MenuCategory.drinks,
      image: 'assets/food/bottled_water.jpg',
    ),
    // Bundles
    MenuItem(
      id: 'b1',
      name: 'Student Steak Meal',
      description: 'Steak & Chicken, fries and iced tea. Show your school ID.',
      price: 399,
      category: MenuCategory.bundles,
      image: 'assets/food/steak_chicken.jpg',
      popular: true,
      hasDoneness: true,
    ),
    MenuItem(
      id: 'b2',
      name: 'Barkada Bundle (good for 4)',
      description: '2 Ribeye, 2 Steakhouse Steak, 2 fries, mash, green beans, 4 iced tea.',
      price: 1999,
      category: MenuCategory.bundles,
      image: 'assets/food/sides_trio.jpg',
      hasDoneness: true,
    ),
  ];
}
