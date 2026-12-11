/// Delivery fee bands around the White Plains – Katipunan store
/// (sample values; adjust here and every screen follows).
class DeliveryBand {
  const DeliveryBand(this.maxKm, this.fee);

  final double maxKm;
  final int fee;
}

class DeliveryFees {
  DeliveryFees._();

  static const List<DeliveryBand> bands = [
    DeliveryBand(3, 59),
    DeliveryBand(5, 79),
    DeliveryBand(7, 99),
  ];

  /// Orders at or above this subtotal get free delivery.
  static const int freeDeliveryOver = 800;

  /// Demo customer is 2.4 km from the store (Loyola Heights).
  static const double demoDistanceKm = 2.4;

  static int? forDistance(double km) {
    for (final band in bands) {
      if (km <= band.maxKm) return band.fee;
    }
    return null;
  }

  static int get demoFee => forDistance(demoDistanceKm) ?? bands.last.fee;
}
