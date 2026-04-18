// class Produce {
//   final String id;
//   final String name;
//   final String? description;
//   final String category;
//   final String? variety;
//   final double quantity;
//   final String unit;
//   final double pricePerUnit;
//   final DateTime availableFrom;
//   final DateTime? availableTo;
//   final bool isOrganic;
//   final bool isFresh;
//   final DateTime? harvestDate;
//   final String? grade;
//   final List<String> images;
//   final String farmLocation;
//   final String city;
//   final String state;
//   final String country;
//   final String farmerId;
//   final double? qualityScore;
//   final double? predictedPrice;
//   final Map<String, dynamic>? priceHistory;
//   final double? demandScore;
//   final double? scamRiskScore;
//   final List<String> scamIndicators;
//   final DateTime? lastAnalyzed;
//   final bool isAvailable;
//   final bool isFeatured;
//   final bool isVerified;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//   final bool status;
//
//   Produce({
//     required this.id,
//     required this.name,
//     this.description,
//     required this.category,
//     this.variety,
//     required this.quantity,
//     required this.unit,
//     required this.pricePerUnit,
//     required this.availableFrom,
//     this.availableTo,
//     required this.isOrganic,
//     required this.isFresh,
//     this.harvestDate,
//     this.grade,
//     required this.images,
//     required this.farmLocation,
//     required this.city,
//     required this.state,
//     required this.country,
//     required this.farmerId,
//     this.qualityScore,
//     this.predictedPrice,
//     this.priceHistory,
//     this.demandScore,
//     this.scamRiskScore,
//     required this.scamIndicators,
//     this.lastAnalyzed,
//     required this.isAvailable,
//     required this.isFeatured,
//     required this.isVerified,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.status,
//   });
//
//   factory Produce.fromJson(Map<String, dynamic> json) {
//     return Produce(
//       id: json['id'],
//       name: json['name'],
//       description: json['description'],
//       category: json['category'],
//       variety: json['variety'],
//       quantity: json['quantity']?.toDouble(),
//       unit: json['unit'],
//       pricePerUnit: json['pricePerUnit']?.toDouble(),
//       availableFrom: DateTime.parse(json['availableFrom']),
//       availableTo: json['availableTo'] != null
//           ? DateTime.parse(json['availableTo'])
//           : null,
//       isOrganic: json['isOrganic'] ?? false,
//       isFresh: json['isFresh'] ?? true,
//       harvestDate: json['harvestDate'] != null
//           ? DateTime.parse(json['harvestDate'])
//           : null,
//       grade: json['grade'],
//       images: List<String>.from(json['images'] ?? []),
//       farmLocation: json['farmLocation'],
//       city: json['city'],
//       state: json['state'],
//       country: json['country'],
//       farmerId: json['farmerId'],
//       qualityScore: json['qualityScore']?.toDouble(),
//       predictedPrice: json['predictedPrice']?.toDouble(),
//       priceHistory: json['priceHistory'],
//       demandScore: json['demandScore']?.toDouble(),
//       scamRiskScore: json['scamRiskScore']?.toDouble(),
//       scamIndicators: List<String>.from(json['scamIndicators'] ?? []),
//       lastAnalyzed: json['lastAnalyzed'] != null
//           ? DateTime.parse(json['lastAnalyzed'])
//           : null,
//       isAvailable: json['isAvailable'] ?? true,
//       isFeatured: json['isFeatured'] ?? false,
//       isVerified: json['isVerified'] ?? false,
//
//       status: json['showStatus']?? false,
//
//       createdAt: DateTime.parse(json['createdAt']),
//       updatedAt: DateTime.parse(json['updatedAt']),
//
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'description': description,
//       'category': category,
//       'variety': variety,
//       'quantity': quantity,
//       'unit': unit,
//       'pricePerUnit': pricePerUnit,
//       'availableFrom': availableFrom.toIso8601String(),
//       'availableTo': availableTo?.toIso8601String(),
//       'isOrganic': isOrganic,
//       'isFresh': isFresh,
//       'harvestDate': harvestDate?.toIso8601String(),
//       'grade': grade,
//       'images': images,
//       'farmLocation': farmLocation,
//       'city': city,
//       'state': state,
//       'country': country,
//       'farmerId': farmerId,
//       'qualityScore': qualityScore,
//       'predictedPrice': predictedPrice,
//       'priceHistory': priceHistory,
//       'demandScore': demandScore,
//       'scamRiskScore': scamRiskScore,
//       'scamIndicators': scamIndicators,
//       'lastAnalyzed': lastAnalyzed?.toIso8601String(),
//       'isAvailable': isAvailable,
//       'isFeatured': isFeatured,
//       'isVerified': isVerified,
//       'createdAt': createdAt.toIso8601String(),
//       'updatedAt': updatedAt.toIso8601String(),
//     };
//   }
//
//   String get formattedPrice => '₹${pricePerUnit.toStringAsFixed(2)}/$unit';
//   double get totalValue => pricePerUnit * quantity;
//   bool get isHighRisk => scamRiskScore != null && scamRiskScore! > 70;
//   bool get isMediumRisk => scamRiskScore != null && scamRiskScore! > 30 && scamRiskScore! <= 70;
//   bool get isLowRisk => scamRiskScore == null || scamRiskScore! <= 30;
// }

class Produce {
  final String id;
  final String name;
  final String description;
  final double price;
  final double quantity;
  final String unit;
  final String quality;
  final String status;
  final List<String> images;
  final String category;
  final String location;
  final String harvestDate;
  final String sellerId;
  final String sellerName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Produce({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.quality,
    required this.status,
    required this.images,
    required this.category,
    required this.location,
    required this.harvestDate,
    required this.sellerId,
    required this.sellerName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Produce.fromJson(Map<String, dynamic> json) {
    return Produce(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quantity: (json['quantity'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'kg',
      quality: json['quality'] ?? 'Grade A',
      status: json['status'] ?? 'available',
      images: List<String>.from(json['images'] ?? []),
      category: json['category'] ?? 'Vegetables',
      location: json['location'] ?? '',
      harvestDate: json['harvestDate'] ?? '',
      sellerId: json['sellerId'] ?? '',
      sellerName: json['sellerName'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'quality': quality,
      'status': status,
      'images': images,
      'category': category,
      'location': location,
      'harvestDate': harvestDate,
      'sellerId': sellerId,
      'sellerName': sellerName,
    };
  }
}