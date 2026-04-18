// // TODO Implement this library.
//
// class User {
//   final String id;
//   final String email;
//   final String name;
//   final String phone;
//   final String type; // FARMER, BUSINESS, ADMIN
//   final String status; // PENDING, VERIFIED, SUSPENDED, BLOCKED
//   final String? farmName;
//   final String? farmLocation;
//   final double? farmSize;
//   final String? certification;
//   final int? yearsOfExperience;
//   final String? profileImage;
//   final String? businessName;
//   final String? businessType;
//   final String? businessAddress;
//   final String? taxId;
//   final String? licenseNumber;
//   final String? address;
//   final String city;
//   final String state;
//   final String country;
//   final String? postalCode;
//   final bool emailVerified;
//   final double? riskScore;
//   final double? trustScore;
//   final DateTime? lastLogin;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//
//   User({
//     required this.id,
//     required this.email,
//     required this.name,
//     required this.phone,
//     required this.type,
//     required this.status,
//     this.farmName,
//     this.farmLocation,
//     this.farmSize,
//     this.certification,
//     this.yearsOfExperience,
//     this.profileImage,
//     this.businessName,
//     this.businessType,
//     this.businessAddress,
//     this.taxId,
//     this.licenseNumber,
//     this.address,
//     required this.city,
//     required this.state,
//     required this.country,
//     this.postalCode,
//     required this.emailVerified,
//     this.riskScore,
//     this.trustScore,
//     this.lastLogin,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory User.fromJson(Map<String, dynamic> json) {
//     return User(
//       id: json['id'],
//       email: json['email'],
//       name: json['name'],
//       phone: json['phone'],
//       type: json['type'],
//       status: json['status'],
//       farmName: json['farmName'],
//       farmLocation: json['farmLocation'],
//       farmSize: json['farmSize']?.toDouble(),
//       certification: json['certification'],
//       yearsOfExperience: json['yearsOfExperience'],
//       profileImage: json['profileImage'],
//       businessName: json['businessName'],
//       businessType: json['businessType'],
//       businessAddress: json['businessAddress'],
//       taxId: json['taxId'],
//       licenseNumber: json['licenseNumber'],
//       address: json['address'],
//       city: json['city'],
//       state: json['state'],
//       country: json['country'],
//       postalCode: json['postalCode'],
//       emailVerified: json['emailVerified'] ?? false,
//       riskScore: json['riskScore']?.toDouble(),
//       trustScore: json['trustScore']?.toDouble(),
//       lastLogin: json['lastLogin'] != null
//           ? DateTime.parse(json['lastLogin'])
//           : null,
//       createdAt: DateTime.parse(json['createdAt']),
//       updatedAt: DateTime.parse(json['updatedAt']),
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'email': email,
//       'name': name,
//       'phone': phone,
//       'type': type,
//       'status': status,
//       'farmName': farmName,
//       'farmLocation': farmLocation,
//       'farmSize': farmSize,
//       'certification': certification,
//       'yearsOfExperience': yearsOfExperience,
//       'profileImage': profileImage,
//       'businessName': businessName,
//       'businessType': businessType,
//       'businessAddress': businessAddress,
//       'taxId': taxId,
//       'licenseNumber': licenseNumber,
//       'address': address,
//       'city': city,
//       'state': state,
//       'country': country,
//       'postalCode': postalCode,
//       'emailVerified': emailVerified,
//       'riskScore': riskScore,
//       'trustScore': trustScore,
//       'lastLogin': lastLogin?.toIso8601String(),
//       'createdAt': createdAt.toIso8601String(),
//       'updatedAt': updatedAt.toIso8601String(),
//     };
//   }
//
//   bool get isFarmer => type == 'FARMER';
//   bool get isBusiness => type == 'BUSINESS';
//   bool get isAdmin => type == 'ADMIN';
//   bool get isVerified => status == 'VERIFIED';
// }


class User {
  final String id;
  final String email;
  final String fullName; // Changed from 'name' to 'fullName' to match Produce
  final String phone;
  final String type; // FARMER, BUSINESS, ADMIN
  final String status; // PENDING, VERIFIED, SUSPENDED, BLOCKED
  final String? farmName;
  final String? farmLocation;
  final double? farmSize;
  final String? certification;
  final int? yearsOfExperience;
  final String? profileImage;
  final String? businessName;
  final String? businessType;
  final String? businessAddress;
  final String? taxId;
  final String? licenseNumber;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final bool emailVerified;
  final double? riskScore;
  final double? trustScore;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Additional fields to support Produce integration
  final String? bio;
  final double? rating;
  final int? totalTransactions;
  final int? activeListings;
  final List<String>? specialties;
  final bool? isPremium;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.type,
    required this.status,
    this.farmName,
    this.farmLocation,
    this.farmSize,
    this.certification,
    this.yearsOfExperience,
    this.profileImage,
    this.businessName,
    this.businessType,
    this.businessAddress,
    this.taxId,
    this.licenseNumber,
    this.address,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    required this.emailVerified,
    this.riskScore,
    this.trustScore,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
    this.bio,
    this.rating,
    this.totalTransactions,
    this.activeListings,
    this.specialties,
    this.isPremium,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? json['name'] ?? '', // Supports both 'fullName' and 'name'
      phone: json['phone'] ?? '',
      type: json['type'] ?? 'FARMER',
      status: json['status'] ?? 'PENDING',
      farmName: json['farmName'],
      farmLocation: json['farmLocation'],
      farmSize: json['farmSize']?.toDouble(),
      certification: json['certification'],
      yearsOfExperience: json['yearsOfExperience'],
      profileImage: json['profileImage'],
      businessName: json['businessName'],
      businessType: json['businessType'],
      businessAddress: json['businessAddress'],
      taxId: json['taxId'],
      licenseNumber: json['licenseNumber'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      postalCode: json['postalCode'],
      emailVerified: json['emailVerified'] ?? false,
      riskScore: json['riskScore']?.toDouble(),
      trustScore: json['trustScore']?.toDouble(),
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      bio: json['bio'],
      rating: json['rating']?.toDouble(),
      totalTransactions: json['totalTransactions'],
      activeListings: json['activeListings'],
      specialties: json['specialties'] != null
          ? List<String>.from(json['specialties'])
          : null,
      isPremium: json['isPremium'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'phone': phone,
      'type': type,
      'status': status,
      'farmName': farmName,
      'farmLocation': farmLocation,
      'farmSize': farmSize,
      'certification': certification,
      'yearsOfExperience': yearsOfExperience,
      'profileImage': profileImage,
      'businessName': businessName,
      'businessType': businessType,
      'businessAddress': businessAddress,
      'taxId': taxId,
      'licenseNumber': licenseNumber,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'emailVerified': emailVerified,
      'riskScore': riskScore,
      'trustScore': trustScore,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'bio': bio,
      'rating': rating,
      'totalTransactions': totalTransactions,
      'activeListings': activeListings,
      'specialties': specialties,
      'isPremium': isPremium,
    };
  }

  // Convenience getters
  bool get isFarmer => type == 'FARMER';
  bool get isBusiness => type == 'BUSINESS';
  bool get isAdmin => type == 'ADMIN';
  bool get isVerified => status == 'VERIFIED';
  bool get isPending => status == 'PENDING';
  bool get isSuspended => status == 'SUSPENDED';
  bool get isBlocked => status == 'BLOCKED';

  // For Produce integration - provides seller name
  String get sellerName => businessName ?? fullName;

  // Location for Produce integration
  String get location {
    if (city != null && state != null) {
      return '$city, $state';
    } else if (city != null) {
      return city!;
    } else if (state != null) {
      return state!;
    }
    return country ?? 'Location not specified';
  }

  // Display name based on type
  String get displayName {
    if (isFarmer && farmName != null) return farmName!;
    if (isBusiness && businessName != null) return businessName!;
    return fullName;
  }

  // Profile completeness score (0-100)
  double get profileCompleteness {
    double score = 0;
    if (fullName.isNotEmpty) score += 20;
    if (phone.isNotEmpty) score += 20;
    if (profileImage != null) score += 10;
    if (emailVerified) score += 10;
    if (isFarmer) {
      if (farmName != null) score += 10;
      if (farmLocation != null) score += 10;
      if (certification != null) score += 10;
    } else if (isBusiness) {
      if (businessName != null) score += 10;
      if (businessAddress != null) score += 10;
      if (licenseNumber != null) score += 10;
    }
    if (city != null) score += 10;
    return score;
  }


  get photoUrl => "";

  String get message => " sehr gut";

  // Create a simplified version for chat/profile cards
  Map<String, dynamic> toSimpleMap() {
    return {
      'id': id,
      'name': displayName,
      'email': email,
      'phone': phone,
      'type': type,
      'profileImage': profileImage,
      'rating': rating,
      'trustScore': trustScore,
      'location': location,
      'isVerified': isVerified,
    };
  }
}