import 'cart_line.dart';

enum PaymentMethod { getpaygo, gcash, maya, card, cod }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.getpaygo:
        return 'GetPayGo';
      case PaymentMethod.gcash:
        return 'GCash';
      case PaymentMethod.maya:
        return 'Maya';
      case PaymentMethod.card:
        return 'Credit / debit card';
      case PaymentMethod.cod:
        return 'Cash on delivery';
    }
  }

  String get hint {
    switch (this) {
      case PaymentMethod.getpaygo:
        return 'Pay on the spot from your phone';
      case PaymentMethod.gcash:
        return 'Pay with your GCash wallet';
      case PaymentMethod.maya:
        return 'Pay with your Maya wallet';
      case PaymentMethod.card:
        return 'Visa or Mastercard';
      case PaymentMethod.cod:
        return 'Pay the rider in cash';
    }
  }
}

enum FulfilmentType { delivery, pickup, dineIn }

extension FulfilmentLabel on FulfilmentType {
  String get label {
    switch (this) {
      case FulfilmentType.delivery:
        return 'Delivery';
      case FulfilmentType.pickup:
        return 'Pickup';
      case FulfilmentType.dineIn:
        return 'Dine in';
    }
  }
}

/// Overall progress of an order.
enum OrderStage { placed, grilling, ready, riderBooked, onTheWay, completed }

class RiderInfo {
  const RiderInfo({required this.name, required this.plate, required this.phone, required this.provider});

  final String name;
  final String plate;
  final String phone;
  final String provider;
}

class Order {
  Order({
    required this.id,
    required this.createdAt,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.payment,
    required this.type,
    required this.address,
    required this.pointsEarned,
    required this.stampsEarned,
    this.table,
    this.paymentRef,
    this.stage = OrderStage.placed,
    this.rider,
  });

  final String id;
  final DateTime createdAt;
  final List<CartLine> lines;
  final int subtotal;
  final int deliveryFee;
  final int discount;
  final PaymentMethod payment;
  final FulfilmentType type;
  final String address;
  final int pointsEarned;
  final int stampsEarned;

  /// Table number for dine-in orders.
  final int? table;

  /// GetPayGo or e-wallet reference number.
  final String? paymentRef;
  OrderStage stage;
  RiderInfo? rider;

  int get total => subtotal + deliveryFee - discount;
  int get itemCount => lines.fold(0, (sum, l) => sum + l.qty);
  bool get isActive => stage != OrderStage.completed;
}
