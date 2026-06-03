import 'dart:math';
import 'package:medmind/models/models.dart';
import 'database_service.dart';

class MedicineService {
  static final MedicineService _instance = MedicineService._internal();
  factory MedicineService() => _instance;
  MedicineService._internal();

  // ── Store CRUD ────────────────────────────────────────────────────────────
  Future<StoreModel> createStore(StoreModel store) async {
    final db = await DatabaseService().database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    final s = StoreModel(
      id: id,
      ownerId: store.ownerId,
      storeName: store.storeName,
      address: store.address,
      latitude: store.latitude,
      longitude: store.longitude,
      phone: store.phone,
      licenseNumber: store.licenseNumber,
      createdAt: DateTime.now(),
    );

    await db.insert('stores', s.toMap());
    return s;
  }

  Future<StoreModel?> getStoreByOwner(String ownerId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'stores',
      where: 'ownerId = ?',
      whereArgs: [ownerId],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return StoreModel.fromMap(results.first);
  }

  Future<void> updateStore(StoreModel store) async {
    final db = await DatabaseService().database;
    await db.update(
      'stores',
      store.toMap(),
      where: 'id = ?',
      whereArgs: [store.id],
    );
  }

  // ── Medicine CRUD ─────────────────────────────────────────────────────────
  Future<MedicineModel> addMedicine(MedicineModel medicine) async {
    final db = await DatabaseService().database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    final m = MedicineModel(
      id: id,
      storeId: medicine.storeId,
      barcode: medicine.barcode,
      name: medicine.name,
      genericName: medicine.genericName,
      manufacturer: medicine.manufacturer,
      description: medicine.description,
      ingredients: medicine.ingredients,
      activeIngredients: medicine.activeIngredients,
      sideEffects: medicine.sideEffects,
      usages: medicine.usages,
      allergenWarnings: medicine.allergenWarnings,
      price: medicine.price,
      dosage: medicine.dosage,
      category: medicine.category,
      imageUrl: medicine.imageUrl,
      expiryDate: medicine.expiryDate,
      stockQuantity: medicine.stockQuantity,
      requiresPrescription: medicine.requiresPrescription,
      isAvailable: medicine.isAvailable,
      addedAt: DateTime.now(),
    );

    final map = m.toMap();
    // Convert lists to strings for SQLite
    map['ingredients'] = DatabaseService.listToString(m.ingredients);
    map['activeIngredients'] = DatabaseService.listToString(m.activeIngredients);
    map['sideEffects'] = DatabaseService.listToString(m.sideEffects);
    map['usages'] = DatabaseService.listToString(m.usages);
    map['allergenWarnings'] = DatabaseService.listToString(m.allergenWarnings);
    // Convert bool to int for SQLite
    map['requiresPrescription'] = m.requiresPrescription ? 1 : 0;
    map['isAvailable'] = m.isAvailable ? 1 : 0;

    await db.insert('medicines', map);
    return m;
  }

  Future<void> updateMedicine(MedicineModel medicine) async {
    final db = await DatabaseService().database;
    final map = medicine.toMap();
    map['ingredients'] = DatabaseService.listToString(medicine.ingredients);
    map['activeIngredients'] = DatabaseService.listToString(medicine.activeIngredients);
    map['sideEffects'] = DatabaseService.listToString(medicine.sideEffects);
    map['usages'] = DatabaseService.listToString(medicine.usages);
    map['allergenWarnings'] = DatabaseService.listToString(medicine.allergenWarnings);
    map['requiresPrescription'] = medicine.requiresPrescription ? 1 : 0;
    map['isAvailable'] = medicine.isAvailable ? 1 : 0;

    await db.update(
      'medicines',
      map,
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  Future<void> deleteMedicine(String medicineId) async {
    final db = await DatabaseService().database;
    await db.delete('medicines', where: 'id = ?', whereArgs: [medicineId]);
  }

  Stream<List<MedicineModel>> getMedicinesByStore(String storeId) async* {
    final db = await DatabaseService().database;
    final results = await db.query(
      'medicines',
      where: 'storeId = ?',
      whereArgs: [storeId],
      orderBy: 'addedAt DESC',
    );

    yield results.map((d) => MedicineModel.fromMap(d)).toList();
  }

  Future<MedicineModel?> getMedicineByBarcode(String barcode) async {
    final db = await DatabaseService().database;
    final cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return null;
    
    // 1. Try exact match using rawQuery for better web stability
    final results = await db.rawQuery(
      'SELECT * FROM medicines WHERE barcode = ? AND isAvailable = 1 LIMIT 1',
      [cleanBarcode],
    );

    if (results.isNotEmpty) {
      return MedicineModel.fromMap(results.first);
    }

    // 2. Try partial match
    final partialResults = await db.rawQuery(
      'SELECT * FROM medicines WHERE barcode LIKE ? AND isAvailable = 1 LIMIT 1',
      ['%$cleanBarcode%'],
    );
    
    if (partialResults.isNotEmpty) {
      return MedicineModel.fromMap(partialResults.first);
    }

    return null;
  }

  // ── Nearby / Search ───────────────────────────────────────────────────────
  Future<List<MedicineModel>> getNearbyMedicines({
    required double lat,
    required double lng,
    double radiusKm = 150.0,
    String? nameQuery,
  }) async {
    final db = await DatabaseService().database;
    
    // 1. Get all stores and filter by distance locally
    final allStores = await db.query('stores');
    final nearbyStoreIds = allStores
        .map((s) => StoreModel.fromMap(s))
        .where((s) => _haversineDistance(lat, lng, s.latitude, s.longitude) <= radiusKm)
        .map((s) => s.id)
        .toList();

    if (nearbyStoreIds.isEmpty) return [];

    // 2. Query medicines in those stores
    final placeholders = List.filled(nearbyStoreIds.length, '?').join(',');
    final medResults = await db.query(
      'medicines',
      where: 'storeId IN ($placeholders) AND isAvailable = 1',
      whereArgs: nearbyStoreIds,
    );

    final medicines = medResults.map((d) => MedicineModel.fromMap(d)).toList();

    if (nameQuery != null && nameQuery.isNotEmpty) {
      final lq = nameQuery.toLowerCase();
      return medicines.where((m) =>
          m.name.toLowerCase().contains(lq) ||
          (m.genericName?.toLowerCase().contains(lq) ?? false) ||
          m.usages.any((u) => u.toLowerCase().contains(lq))).toList();
    }

    return medicines;
  }

  // ── Recommendations ───────────────────────────────────────────────────────
  Future<List<MedicineModel>> getRecommendedMedicines({
    required UserModel user,
    required double lat,
    required double lng,
    double radiusKm = 150.0,
  }) async {
    if (user.diseases.isEmpty) return [];

    final db = await DatabaseService().database;
    
    // 1. Get nearby stores
    final allStores = await db.query('stores');
    final nearbyStoreIds = allStores
        .map((s) => StoreModel.fromMap(s))
        .where((s) => _haversineDistance(lat, lng, s.latitude, s.longitude) <= radiusKm)
        .map((s) => s.id)
        .toList();

    if (nearbyStoreIds.isEmpty) return [];

    // 2. Query all available medicines in those stores
    final placeholders = List.filled(nearbyStoreIds.length, '?').join(',');
    final medResults = await db.query(
      'medicines',
      where: 'storeId IN ($placeholders) AND isAvailable = 1',
      whereArgs: nearbyStoreIds,
    );

    final medicines = medResults.map((d) => MedicineModel.fromMap(d)).toList();

    // 3. Filter medicines that treat user's diseases (keyword match)
    final recommended = medicines.where((m) {
      final mUsages = m.usages.map((u) => u.toLowerCase()).toList();
      return user.diseases.any((d) {
        final ld = d.toLowerCase();
        return mUsages.any((u) => u.contains(ld)) || m.name.toLowerCase().contains(ld) || (m.genericName?.toLowerCase().contains(ld) ?? false);
      });
    }).toList();

    return recommended;
  }

  Future<Map<String, StoreModel>> getStoresMap(List<String> ids) async {
    if (ids.isEmpty) return {};
    final db = await DatabaseService().database;
    final placeholders = List.filled(ids.length, '?').join(',');
    final results = await db.query(
      'stores',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
    return {for (var r in results) r['id'] as String : StoreModel.fromMap(r)};
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  double _haversineDistance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLon = (lon2 - lon1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }
}
