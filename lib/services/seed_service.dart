import 'package:sqflite/sqflite.dart';
import 'package:medmind/core/constants/app_constants.dart';

class SeedService {
  static Future<void> seedIfEmpty(Database db) async {
    print('DEBUG: Checking database seeding...');
    // Force refresh if store count is not exactly 5 (Toba list update)
    try {
      final storeCountBefore = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM stores')) ?? 0;
      print('DEBUG: Store count before check: $storeCountBefore');
      
      if (storeCountBefore != 5) {
        print('DEBUG: Count is not 5. Wiping database to refresh Toba-only stores...');
        await db.delete('medicines');
        await db.delete('stores');
        await db.delete('users');
      }
    } catch (e) {
      print('DEBUG: Seeding error: $e');
    }

    final storeCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM stores'));
    print('DEBUG: Total stores after check: $storeCount');
    
    if (storeCount != null && storeCount > 0) {
      print('DEBUG: Stores already seeded. Skipping.');
      return;
    }
    print('DEBUG: Starting fresh seed process...');

    // 1. Seed Dispensers & Stores (Faisalabad Region)
    final stores = [
      {
        'id': 'toba_store_1',
        'name': 'Indigo Pharmacy',
        'address': 'Chichawatni - Rajana Rd, Housing Colony Toba Tek Singh',
        'lat': 30.9664,
        'lng': 72.4831,
        'phone': '(046) 2514007',
        'ownerName': 'Zohaib Hassan',
        'email': 'zohaib@indigo.com'
      },
      {
        'id': 'toba_store_2',
        'name': 'Al Javaid Pharmacy',
        'address': 'FCH+VPV, Allama Iqbal Rd, Mohalla Eidgah Colony, Toba Tek Singh',
        'lat': 30.9712,
        'lng': 72.4845,
        'phone': '(046) 2516374',
        'ownerName': 'Javaid Iqbal',
        'email': 'javaid@aljavaid.com'
      },
      {
        'id': 'toba_store_3',
        'name': 'Noor Pharmacy',
        'address': 'Toba Tek Singh - Rajana Rd, Toba Tek Singh, 36050',
        'lat': 30.9645,
        'lng': 72.4802,
        'phone': '(046) 2515150',
        'ownerName': 'Noor Muhammad',
        'email': 'noor@noorpharma.com'
      },
      {
        'id': 'toba_store_4',
        'name': 'National Pharmacy',
        'address': 'Corner Qasamia Road and Rajana Road Shop # 1, Toba Tek Singh, 36050',
        'lat': 30.9678,
        'lng': 72.4815,
        'phone': '0332 8174455',
        'ownerName': 'Bilal Ahmad',
        'email': 'bilal@national.com'
      },
      {
        'id': 'toba_store_5',
        'name': 'Doctor Pharmacy',
        'address': 'XF8Q+CV8 Doctor Pharmacy, Main Rd, Faiz Colony, Toba Tek Singh',
        'lat': 30.9750,
        'lng': 72.4880,
        'phone': '0370 0484608',
        'ownerName': 'Saad Khan',
        'email': 'saad@doctor.com'
      },
    ];

    for (var s in stores) {
      // Create user (owner)
      final ownerId = s['id'].toString() + '_owner';
      await db.insert('users', {
        'uid': ownerId,
        'name': s['ownerName'],
        'email': s['email'],
        'role': AppConstants.roleDispenser,
        'phone': s['phone'],
        'diseases': '',
        'allergies': '',
        'bloodGroup': 'N/A',
        'age': 35,
        'gender': 'Male',
        'createdAt': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      // Create store
      await db.insert('stores', {
        'id': s['id'],
        'ownerId': ownerId,
        'storeName': s['name'],
        'address': s['address'],
        'latitude': s['lat'],
        'longitude': s['lng'],
        'phone': s['phone'],
        'licenseNumber': 'FSD-${s['id']}-2024',
        'createdAt': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      // 2. Seed Medicines for each store
      await _seedMedicinesForStore(db, s['id'].toString());
    }
  }

  static Future<void> _seedMedicinesForStore(Database db, String storeId) async {
    final now = DateTime.now().toIso8601String();

    final medicineTemplates = [
      {
        'name': 'Panadol (Paracetamol)',
        'generic': 'Paracetamol',
        'category': 'Pain Relief',
        'dosage': '500mg',
        'price': 45.0,
        'barcode': '5012345678901',
        'sideEffects': 'Nausea, Skin rash',
        'usages': 'Headache, Fever, Body pain',
        'ingredients': 'Paracetamol, Maize starch, Pregelatinised starch'
      },
      {
        'name': 'Augmentin',
        'generic': 'Amoxicillin / Clavulanic Acid',
        'category': 'Antibiotic',
        'dosage': '625mg',
        'price': 380.0,
        'barcode': '6012345678902',
        'sideEffects': 'Diarrhea, Dizziness',
        'usages': 'Bacterial infections, Sinusitus',
        'ingredients': 'Amoxicillin Trihydrate, Potassium Clavulanate'
      },
      {
        'name': 'Arinac',
        'generic': 'Ibuprofen / Pseudoephedrine',
        'category': 'Cold & flu',
        'dosage': '200mg/30mg',
        'price': 120.0,
        'barcode': '7012345678903',
        'sideEffects': 'Dry mouth, Insomnia',
        'usages': 'Common cold, Nasal congestion',
        'ingredients': 'Ibuprofen, Pseudoephedrine Hydrochloride'
      },
      {
        'name': 'Rigix',
        'generic': 'Cetirizine Hydrochloride',
        'category': 'Anti-Allergy',
        'dosage': '10mg',
        'price': 180.0,
        'barcode': '8012345678904',
        'sideEffects': 'Drowsiness, Dry mouth',
        'usages': 'Allergic rhinitis, Urticaria',
        'ingredients': 'Cetirizine HCl, Lactose monohydrate'
      },
      {
        'name': 'Flagyl',
        'generic': 'Metronidazole',
        'category': 'Anti-Infective',
        'dosage': '400mg',
        'price': 75.0,
        'barcode': '9012345678905',
        'sideEffects': 'Metallic taste, Nausea',
        'usages': 'Amoebiasis, Dental infections',
        'ingredients': 'Metronidazole, Povidone'
      },
      {
        'name': 'Gaviscon liquid',
        'generic': 'Sodium Alginate / Potassium Bicarbonate',
        'category': 'Gastro',
        'dosage': '100ml',
        'price': 250.0,
        'barcode': '1112345678906',
        'sideEffects': 'Bloating',
        'usages': 'Heartburn, Indigestion',
        'ingredients': 'Sodium alginate, Potassium bicarbonate'
      },
      {
        'name': 'Softin',
        'generic': 'Loratadine',
        'category': 'Anti-Allergy',
        'dosage': '10mg',
        'price': 220.0,
        'barcode': '2212345678907',
        'sideEffects': 'Headache, Fatigue',
        'usages': 'Allergies, Hay fever',
        'ingredients': 'Loratadine, Magnesium stearate'
      },
      {
        'name': 'Brufen',
        'generic': 'Ibuprofen',
        'category': 'Pain Relief',
        'dosage': '400mg',
        'price': 90.0,
        'barcode': '3312345678908',
        'sideEffects': 'Stomach pain, Nausea',
        'usages': 'Pain, Fever, Inflammation',
        'ingredients': 'Ibuprofen, Microcrystalline cellulose'
      },
      {
        'name': 'Treviamet',
        'generic': 'Sitagliptin / Metformin',
        'category': 'Diabetes',
        'dosage': '50mg/500mg',
        'price': 1250.0,
        'barcode': '81089640002234821728011310382FA6',
        'sideEffects': 'Nausea, Low blood sugar',
        'usages': 'Type 2 Diabetes, Blood sugar control',
        'ingredients': 'Sitagliptin Phosphate, Metformin Hydrochloride'
      },
    ];

    for (var m in medicineTemplates) {
      await db.insert('medicines', {
        'id': 'med_${storeId}_${m['barcode']}',
        'storeId': storeId,
        'barcode': m['barcode'],
        'name': m['name'],
        'genericName': m['generic'],
        'manufacturer': 'Local Manufacturer',
        'description': 'Trusted medicine for ${m['usages']}',
        'ingredients': m['ingredients'],
        'activeIngredients': m['generic'],
        'sideEffects': m['sideEffects'],
        'usages': m['usages'],
        'allergenWarnings': 'Contains ${m['ingredients']}',
        'price': m['price'],
        'dosage': m['dosage'],
        'category': m['category'],
        'imageUrl': null,
        'stockQuantity': 100,
        'requiresPrescription': (m['category'] == 'Antibiotic') ? 1 : 0,
        'addedAt': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
