import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../data/delivery_fees.dart';
import '../data/repository.dart';
import '../models/cart_line.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

/// All app state for the demo: cart, dine-in table, orders, rewards and
/// the GetPayGo wallet.
class AppState extends ChangeNotifier {
  AppState(this.repo);

  final MenuRepository repo;

  // ---------------- Navigation ----------------
  int _tab = 0;
  int get tab => _tab;
  void setTab(int index) {
    if (_tab == index) return;
    _tab = index;
    notifyListeners();
  }

  MenuCategory? _menuCategory;
  MenuCategory? get menuCategory => _menuCategory;
  void setMenuCategory(MenuCategory? c) {
    _menuCategory = c;
    notifyListeners();
  }

  /// Opens the Menu tab on a category (null = all).
  void openMenu([MenuCategory? category]) {
    _menuCategory = category;
    _tab = 1;
    notifyListeners();
  }

  // ---------------- Customer (demo profile) ----------------
  String customerName = 'Juan Dela Cruz';
  String phone = '0917 123 4567';
  String address = 'Unit 4, Xavierville Ave., Loyola Heights, Quezon City';
  final String referralCode = 'STEAKJUAN';
  int points = 80;
  int steakStamps = 2;
  bool welcomeVoucherUsed = false;

  static const int welcomeVoucher = 50;
  static const int pointsPerReward = 100;
  static const int stampsForReward = 6;

  void updateAddress(String value) {
    address = value.trim().isEmpty ? address : value.trim();
    notifyListeners();
  }

  // ---------------- Dine in (table QR) ----------------
  int? _table;
  int? get table => _table;

  /// Called after scanning the QR on a table tent.
  void setTable(int? number) {
    _table = number;
    notifyListeners();
  }

  // ---------------- GetPayGo wallet (demo) ----------------
  int gpgBalance = 2500;

  /// Demo reference number like GPG-SC-7F3K2A.
  String newPaymentRef() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    final code = List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
    return 'GPG-SC-$code';
  }

  // ---------------- Cart ----------------
  final Map<String, CartLine> _cart = <String, CartLine>{};

  List<CartLine> get cartLines => _cart.values.toList(growable: false);
  bool get cartIsEmpty => _cart.isEmpty;
  int get cartCount => _cart.values.fold(0, (sum, l) => sum + l.qty);
  int get subtotal => _cart.values.fold(0, (sum, l) => sum + l.total);

  /// Total quantity of a dish across all doneness choices.
  int qtyOfItem(String itemId) =>
      _cart.values.where((l) => l.item.id == itemId).fold(0, (sum, l) => sum + l.qty);

  void add(MenuItem item, {String? doneness, int qty = 1}) {
    final key = CartLine.keyFor(item, doneness);
    final line = _cart[key];
    if (line == null) {
      _cart[key] = CartLine(item, doneness: doneness, qty: qty);
    } else {
      line.qty += qty;
    }
    notifyListeners();
  }

  void addOne(String key) {
    final line = _cart[key];
    if (line == null) return;
    line.qty++;
    notifyListeners();
  }

  void removeOne(String key) {
    final line = _cart[key];
    if (line == null) return;
    line.qty--;
    if (line.qty <= 0) _cart.remove(key);
    notifyListeners();
  }

  /// Removes one of a dish without doneness (used by the quick stepper).
  void removeOneOfItem(MenuItem item) => removeOne(CartLine.keyFor(item, null));

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int deliveryFeeFor(FulfilmentType type) {
    if (_cart.isEmpty || type != FulfilmentType.delivery) return 0;
    if (subtotal >= DeliveryFees.freeDeliveryOver) return 0;
    return DeliveryFees.demoFee;
  }

  int get discount => (!welcomeVoucherUsed && subtotal > 0) ? min(welcomeVoucher, subtotal) : 0;

  int totalFor(FulfilmentType type) => subtotal + deliveryFeeFor(type) - discount;

  int get steaksInCart => _cart.values
      .where((l) => l.item.category == MenuCategory.steak)
      .fold(0, (sum, l) => sum + l.qty);

  // ---------------- Orders ----------------
  final List<Order> _orders = <Order>[];
  final Map<String, Timer> _timers = <String, Timer>{};

  List<Order> get orders => List.unmodifiable(_orders.reversed);

  Order? orderById(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Order? get activeOrder {
    for (final o in _orders.reversed) {
      if (o.isActive) return o;
    }
    return null;
  }

  /// Turns the cart into an order, then simulates the grill and the rider.
  Order placeOrder({required PaymentMethod payment, required FulfilmentType type, int? table, String? paymentRef}) {
    final earned = subtotal ~/ 10;
    final stamps = steaksInCart;
    final order = Order(
      id: 'SC-${1040 + _orders.length + 1}',
      createdAt: DateTime.now(),
      lines: _cart.values.map((l) => CartLine(l.item, doneness: l.doneness, qty: l.qty)).toList(),
      subtotal: subtotal,
      deliveryFee: deliveryFeeFor(type),
      discount: discount,
      payment: payment,
      type: type,
      address: address,
      pointsEarned: earned,
      stampsEarned: stamps,
      table: type == FulfilmentType.dineIn ? table : null,
      paymentRef: paymentRef,
    );
    if (payment == PaymentMethod.getpaygo) gpgBalance = max(0, gpgBalance - order.total);
    _orders.add(order);
    points += earned;
    steakStamps = min(stampsForReward, steakStamps + stamps);
    welcomeVoucherUsed = true;
    _cart.clear();
    _startSimulation(order);
    notifyListeners();
    return order;
  }

  void _startSimulation(Order order) {
    _timers[order.id]?.cancel();
    _timers[order.id] = Timer.periodic(const Duration(seconds: 3), (timer) {
      final done = _advance(order);
      notifyListeners();
      if (done) {
        timer.cancel();
        _timers.remove(order.id);
      }
    });
  }

  /// Moves the order one step forward. Returns true when finished.
  bool _advance(Order order) {
    switch (order.stage) {
      case OrderStage.placed:
        order.stage = OrderStage.grilling;
        return false;
      case OrderStage.grilling:
        order.stage = OrderStage.ready;
        return false;
      case OrderStage.ready:
        if (order.type != FulfilmentType.delivery) {
          order.stage = OrderStage.completed;
          return true;
        }
        order.rider = const RiderInfo(name: 'Mark R.', plate: 'NBC 1234', phone: '0917 555 0142', provider: 'Lalamove');
        order.stage = OrderStage.riderBooked;
        return false;
      case OrderStage.riderBooked:
        order.stage = OrderStage.onTheWay;
        return false;
      case OrderStage.onTheWay:
        order.stage = OrderStage.completed;
        return true;
      case OrderStage.completed:
        return true;
    }
  }

  // ---------------- Rewards ----------------
  int get rewardsAvailable => points ~/ pointsPerReward;
  double get rewardProgress => (points % pointsPerReward) / pointsPerReward;

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    super.dispose();
  }
}

/// Makes [AppState] available to every widget below it.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState notifier, required super.child}) : super(notifier: notifier);

  /// Reads the state and rebuilds the caller when it changes.
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }

  /// Reads the state without subscribing to changes (use in callbacks).
  static AppState read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    assert(element != null, 'AppScope not found in widget tree');
    return (element!.widget as AppScope).notifier!;
  }
}
