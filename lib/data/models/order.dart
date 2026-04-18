class Order {
  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String farmerId;
  final String businessId;
  final double totalAmount;
  final double taxAmount;
  final double shippingAmount;
  final double discountAmount;
  final double finalAmount;
  final String currency;
  final String deliveryAddress;
  final String deliveryCity;
  final String deliveryState;
  final String deliveryCountry;
  final String? deliveryNotes;
  final DateTime? estimatedDelivery;
  final DateTime? actualDelivery;
  final String? paymentMethod;
  final String? transactionId;
  final DateTime? paymentDate;
  final double? riskScore;
  final Map<String, dynamic>? scamDetection;
  final String? flaggedReason;
  final bool requiresReview;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.farmerId,
    required this.businessId,
    required this.totalAmount,
    required this.taxAmount,
    required this.shippingAmount,
    required this.discountAmount,
    required this.finalAmount,
    required this.currency,
    required this.deliveryAddress,
    required this.deliveryCity,
    required this.deliveryState,
    required this.deliveryCountry,
    this.deliveryNotes,
    this.estimatedDelivery,
    this.actualDelivery,
    this.paymentMethod,
    this.transactionId,
    this.paymentDate,
    this.riskScore,
    this.scamDetection,
    this.flaggedReason,
    required this.requiresReview,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderNumber: json['orderNumber'],
      status: json['status'],
      paymentStatus: json['paymentStatus'],
      farmerId: json['farmerId'],
      businessId: json['businessId'],
      totalAmount: json['totalAmount']?.toDouble(),
      taxAmount: json['taxAmount']?.toDouble(),
      shippingAmount: json['shippingAmount']?.toDouble(),
      discountAmount: json['discountAmount']?.toDouble(),
      finalAmount: json['finalAmount']?.toDouble(),
      currency: json['currency'] ?? 'USD',
      deliveryAddress: json['deliveryAddress'],
      deliveryCity: json['deliveryCity'],
      deliveryState: json['deliveryState'],
      deliveryCountry: json['deliveryCountry'],
      deliveryNotes: json['deliveryNotes'],
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.parse(json['estimatedDelivery'])
          : null,
      actualDelivery: json['actualDelivery'] != null
          ? DateTime.parse(json['actualDelivery'])
          : null,
      paymentMethod: json['paymentMethod'],
      transactionId: json['transactionId'],
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'])
          : null,
      riskScore: json['riskScore']?.toDouble(),
      scamDetection: json['scamDetection'],
      flaggedReason: json['flaggedReason'],
      requiresReview: json['requiresReview'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'status': status,
      'paymentStatus': paymentStatus,
      'farmerId': farmerId,
      'businessId': businessId,
      'totalAmount': totalAmount,
      'taxAmount': taxAmount,
      'shippingAmount': shippingAmount,
      'discountAmount': discountAmount,
      'finalAmount': finalAmount,
      'currency': currency,
      'deliveryAddress': deliveryAddress,
      'deliveryCity': deliveryCity,
      'deliveryState': deliveryState,
      'deliveryCountry': deliveryCountry,
      'deliveryNotes': deliveryNotes,
      'estimatedDelivery': estimatedDelivery?.toIso8601String(),
      'actualDelivery': actualDelivery?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'paymentDate': paymentDate?.toIso8601String(),
      'riskScore': riskScore,
      'scamDetection': scamDetection,
      'flaggedReason': flaggedReason,
      'requiresReview': requiresReview,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get formattedTotal => '₹${finalAmount.toStringAsFixed(2)}';
  bool get isPending => status == 'PENDING';
  bool get isConfirmed => status == 'CONFIRMED';
  bool get isProcessing => status == 'PROCESSING';
  bool get isShipped => status == 'SHIPPED';
  bool get isDelivered => status == 'DELIVERED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isDisputed => status == 'DISPUTED';
  bool get isHighRisk => riskScore != null && riskScore! > 70;
}

class OrderItem {
  final String id;
  final String orderId;
  final String produceId;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final String? notes;
  final DateTime createdAt;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.produceId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.notes,
    required this.createdAt,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['orderId'],
      produceId: json['produceId'],
      quantity: json['quantity']?.toDouble(),
      unitPrice: json['unitPrice']?.toDouble(),
      totalPrice: json['totalPrice']?.toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class Review {
  final String id;
  final int rating;
  final String? comment;
  final String orderId;
  final String reviewerId;
  final String reviewedUserId;
  final String? produceId;
  final bool isVerified;
  final int helpfulCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.rating,
    this.comment,
    required this.orderId,
    required this.reviewerId,
    required this.reviewedUserId,
    this.produceId,
    required this.isVerified,
    required this.helpfulCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      rating: json['rating'],
      comment: json['comment'],
      orderId: json['orderId'],
      reviewerId: json['reviewerId'],
      reviewedUserId: json['reviewedUserId'],
      produceId: json['produceId'],
      isVerified: json['isVerified'] ?? false,
      helpfulCount: json['helpfulCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}