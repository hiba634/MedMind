// ─────────────────────────────────────────────────────────────────────────────
// models/user_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'user' | 'dispenser'
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;

  // User-specific fields
  final List<String> diseases;
  final List<String> allergies;
  final String? bloodGroup;
  final int? age;
  final String? gender;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
    this.diseases = const [],
    this.allergies = const [],
    this.bloodGroup,
    this.age,
    this.gender,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] ?? 'user',
        phone: map['phone'],
        avatarUrl: map['avatarUrl'],
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
        diseases: map['diseases'] is String
            ? (map['diseases'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['diseases'] ?? []),
        allergies: map['allergies'] is String
            ? (map['allergies'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['allergies'] ?? []),
        bloodGroup: map['bloodGroup'],
        age: map['age'] is String ? int.tryParse(map['age']) : map['age'],
        gender: map['gender'],
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'createdAt': createdAt.toIso8601String(),
        'diseases': diseases.join('|'),
        'allergies': allergies.join('|'),
        'bloodGroup': bloodGroup,
        'age': age,
        'gender': gender,
      };

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatarUrl,
    List<String>? diseases,
    List<String>? allergies,
    String? bloodGroup,
    int? age,
    String? gender,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email,
        role: role,
        phone: phone ?? this.phone,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt,
        diseases: diseases ?? this.diseases,
        allergies: allergies ?? this.allergies,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        age: age ?? this.age,
        gender: gender ?? this.gender,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// models/store_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class StoreModel {
  final String id;
  final String ownerId;
  final String storeName;
  final String address;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? licenseNumber;
  final String? logoUrl;
  final bool isVerified;
  final double rating;
  final int totalReviews;
  final DateTime createdAt;

  const StoreModel({
    required this.id,
    required this.ownerId,
    required this.storeName,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.licenseNumber,
    this.logoUrl,
    this.isVerified = false,
    this.rating = 0.0,
    this.totalReviews = 0,
    required this.createdAt,
  });

  factory StoreModel.fromMap(Map<String, dynamic> map) => StoreModel(
        id: map['id'] ?? '',
        ownerId: map['ownerId'] ?? '',
        storeName: map['storeName'] ?? '',
        address: map['address'] ?? '',
        latitude: (map['latitude'] ?? 0.0).toDouble(),
        longitude: (map['longitude'] ?? 0.0).toDouble(),
        phone: map['phone'],
        licenseNumber: map['licenseNumber'],
        logoUrl: map['logoUrl'],
        isVerified: map['isVerified'] == 1 || map['isVerified'] == true,
        rating: (map['rating'] ?? 0.0).toDouble(),
        totalReviews: map['totalReviews'] is String 
            ? int.tryParse(map['totalReviews']) ?? 0 
            : (map['totalReviews'] ?? 0),
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'ownerId': ownerId,
        'storeName': storeName,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'phone': phone,
        'licenseNumber': licenseNumber,
        'logoUrl': logoUrl,
        'isVerified': isVerified ? 1 : 0,
        'rating': rating,
        'totalReviews': totalReviews,
        'createdAt': createdAt.toIso8601String(),
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// models/medicine_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class MedicineModel {
  final String id;
  final String storeId;
  final String barcode;
  final String name;
  final String? genericName;
  final String? manufacturer;
  final String? description;
  final List<String> ingredients;
  final List<String> activeIngredients;
  final List<String> sideEffects;
  final List<String> usages; // what it treats
  final List<String> allergenWarnings;
  final double price;
  final String? dosage;
  final String? category;
  final String? imageUrl;
  final DateTime? expiryDate;
  final int stockQuantity;
  final bool requiresPrescription;
  final bool isAvailable;
  final DateTime addedAt;

  const MedicineModel({
    required this.id,
    required this.storeId,
    required this.barcode,
    required this.name,
    this.genericName,
    this.manufacturer,
    this.description,
    this.ingredients = const [],
    this.activeIngredients = const [],
    this.sideEffects = const [],
    this.usages = const [],
    this.allergenWarnings = const [],
    required this.price,
    this.dosage,
    this.category,
    this.imageUrl,
    this.expiryDate,
    this.stockQuantity = 0,
    this.requiresPrescription = false,
    this.isAvailable = true,
    required this.addedAt,
  });

  factory MedicineModel.fromMap(Map<String, dynamic> map) => MedicineModel(
        id: map['id'] ?? '',
        storeId: map['storeId'] ?? '',
        barcode: map['barcode'] ?? '',
        name: map['name'] ?? '',
        genericName: map['genericName'],
        manufacturer: map['manufacturer'],
        description: map['description'],
        ingredients: map['ingredients'] is String
            ? (map['ingredients'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['ingredients'] ?? []),
        activeIngredients: map['activeIngredients'] is String
            ? (map['activeIngredients'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['activeIngredients'] ?? []),
        sideEffects: map['sideEffects'] is String
            ? (map['sideEffects'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['sideEffects'] ?? []),
        usages: map['usages'] is String
            ? (map['usages'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['usages'] ?? []),
        allergenWarnings: map['allergenWarnings'] is String
            ? (map['allergenWarnings'] as String).split('|').where((e) => e.isNotEmpty).toList()
            : List<String>.from(map['allergenWarnings'] ?? []),
        price: (map['price'] ?? 0.0).toDouble(),
        dosage: map['dosage'],
        category: map['category'],
        imageUrl: map['imageUrl'],
        expiryDate: map['expiryDate'] != null
            ? DateTime.tryParse(map['expiryDate'])
            : null,
        stockQuantity: map['stockQuantity'] is String 
            ? int.tryParse(map['stockQuantity']) ?? 0 
            : (map['stockQuantity'] ?? 0),
        requiresPrescription: map['requiresPrescription'] == 1 || map['requiresPrescription'] == true,
        isAvailable: map['isAvailable'] == 1 || map['isAvailable'] == true,
        addedAt: DateTime.tryParse(map['addedAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'storeId': storeId,
        'barcode': barcode,
        'name': name,
        'genericName': genericName,
        'manufacturer': manufacturer,
        'description': description,
        'ingredients': ingredients.join('|'),
        'activeIngredients': activeIngredients.join('|'),
        'sideEffects': sideEffects.join('|'),
        'usages': usages.join('|'),
        'allergenWarnings': allergenWarnings.join('|'),
        'price': price,
        'dosage': dosage,
        'category': category,
        'imageUrl': imageUrl,
        'expiryDate': expiryDate?.toIso8601String(),
        'stockQuantity': stockQuantity,
        'requiresPrescription': requiresPrescription ? 1 : 0,
        'isAvailable': isAvailable ? 1 : 0,
        'addedAt': addedAt.toIso8601String(),
      };

  /// Checks if any of the user's known allergies match this medicine's
  /// ingredients or allergen warnings.
  List<String> checkAllergiesFor(List<String> userAllergies) {
    final all = [...ingredients, ...activeIngredients, ...allergenWarnings]
        .map((e) => e.toLowerCase())
        .toList();
    return userAllergies
        .where((a) => all.any((i) => i.contains(a.toLowerCase())))
        .toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/scan_result_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class ScanResultModel {
  final String barcode;
  final MedicineModel? medicine;
  final String aiResponse;
  final List<String> allergyMatches;
  final bool foundInStore;
  final String? storeId;
  final DateTime scannedAt;

  const ScanResultModel({
    required this.barcode,
    this.medicine,
    required this.aiResponse,
    this.allergyMatches = const [],
    this.foundInStore = false,
    this.storeId,
    required this.scannedAt,
  });

  bool get hasAllergyWarning => allergyMatches.isNotEmpty;
}

// ─────────────────────────────────────────────────────────────────────────────
// models/reminder_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class ReminderModel {
  final String id;
  final String userId;
  final String medicineName;
  final String dosage;
  final String time; // "HH:mm" 24h format
  final bool isActive;
  final String status; // 'pending' | 'taken' | 'missed'
  final DateTime createdAt;

  const ReminderModel({
    required this.id,
    required this.userId,
    required this.medicineName,
    required this.dosage,
    required this.time,
    this.isActive = true,
    this.status = 'pending',
    required this.createdAt,
  });

  factory ReminderModel.fromMap(Map<String, dynamic> map) => ReminderModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        medicineName: map['medicineName'] ?? '',
        dosage: map['dosage'] ?? '',
        time: map['time'] ?? '',
        isActive: map['isActive'] == 1 || map['isActive'] == true,
        status: map['status'] ?? 'pending',
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'medicineName': medicineName,
        'dosage': dosage,
        'time': time,
        'isActive': isActive ? 1 : 0,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// models/prescription_model.dart
// ─────────────────────────────────────────────────────────────────────────────
class PrescriptionModel {
  final String id;
  final String userId;
  final String? doctorName;
  final String? date;
  final String? notes;
  final String? imageUrl;
  final DateTime createdAt;

  const PrescriptionModel({
    required this.id,
    required this.userId,
    this.doctorName,
    this.date,
    this.notes,
    this.imageUrl,
    required this.createdAt,
  });

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) => PrescriptionModel(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        doctorName: map['doctorName'],
        date: map['date'],
        notes: map['notes'],
        imageUrl: map['imageUrl'],
        createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'doctorName': doctorName,
        'date': date,
        'notes': notes,
        'imageUrl': imageUrl,
        'createdAt': createdAt.toIso8601String(),
      };
}
