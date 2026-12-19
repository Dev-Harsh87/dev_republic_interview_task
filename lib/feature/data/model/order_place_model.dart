class OrderSyncStatus {
  static const String pending = 'pending';
  static const String syncing = 'syncing';
  static const String synced = 'synced';
  static const String failed = 'failed';
  static const String rejected = 'rejected';

  static bool isRetryable(String status) =>
      status == pending || status == failed;
}

class OrderPlacedModel {
  final List<Orders> orders;

  OrderPlacedModel({required this.orders});

  factory OrderPlacedModel.fromJson(Map<String, dynamic> json) {
    return OrderPlacedModel(
      orders: (json['orders'] as List<dynamic>? ?? [])
          .map((v) => Orders.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orders': orders.map((v) => v.toJson()).toList(),
    };
  }
}

int calculateDiscountCents(int subtotalCents, int discountPercent) {
  return ((subtotalCents * discountPercent) + 50) ~/ 100;
}

class Orders {
  final String clientOrderId;
  final String customerName;
  final String orderDate;
  final List<Items> items;
  final int subtotalCents;
  final int discountPercent;
  final int totalCents;
  final String syncStatus;

  Orders({
    required this.clientOrderId,
    required this.customerName,
    required this.orderDate,
    required this.items,
    int? subtotalCents,
    this.discountPercent = 0,
    required this.totalCents,
    this.syncStatus = 'pending',
  }) : subtotalCents = subtotalCents ?? totalCents;

  int get discountCents => subtotalCents - totalCents;

  factory Orders.fromJson(Map<String, dynamic> json) {
    final total = json['totalCents'] as int? ?? 0;
    return Orders(
      clientOrderId: json['clientOrderId'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      orderDate: json['orderDate'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((v) => Items.fromJson(v as Map<String, dynamic>))
          .toList(),
      subtotalCents: json['subtotalCents'] as int? ?? total,
      discountPercent: json['discountPercent'] as int? ?? 0,
      totalCents: total,
      syncStatus: json['syncStatus'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clientOrderId': clientOrderId,
      'customerName': customerName,
      'orderDate': orderDate,
      'items': items.map((v) => v.toJson()).toList(),
      'subtotalCents': subtotalCents,
      'discountPercent': discountPercent,
      'totalCents': totalCents,
    };
  }
}

class Items {
  final String productName;
  final int quantity;
  final int unitPriceCents;

  Items({
    required this.productName,
    required this.quantity,
    required this.unitPriceCents,
  });

  factory Items.fromJson(Map<String, dynamic> json) {
    return Items(
      productName: json['productName'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      unitPriceCents: json['unitPriceCents'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productName': productName,
      'quantity': quantity,
      'unitPriceCents': unitPriceCents,
    };
  }
}
