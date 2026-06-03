import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import '../core/constants/app_constants.dart';

class BarcodeService {
  static final BarcodeService _instance = BarcodeService._internal();
  factory BarcodeService() => _instance;
  BarcodeService._internal();

  // ── Lookup barcode via OpenFDA ────────────────────────────────────────────
  Future<Map<String, dynamic>> lookupBarcode(String barcode) async {
    // 1. Try OpenFDA drug label search
    final fdaResult = await _lookupOpenFDA(barcode);
    if (fdaResult.isNotEmpty) return fdaResult;

    // 2. Fallback to Open Food Facts (for non-prescription items / OTC)
    final offResult = await _lookupOpenFoodFacts(barcode);
    if (offResult.isNotEmpty) return offResult;

    return {'barcode': barcode, 'found': false};
  }

  Future<Map<String, dynamic>> _lookupOpenFDA(String barcode) async {
    try {
      // Search by package NDC / barcode
      final url =
          '${AppConstants.openFdaBaseUrl}/label.json?search=package_ndc:"$barcode"&limit=1';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return _parseFdaLabel(results.first, barcode);
        }
      }

      // Try UPC search
      final url2 =
          '${AppConstants.openFdaBaseUrl}/label.json?search=openfda.upc:"$barcode"&limit=1';
      final response2 = await http.get(Uri.parse(url2));
      if (response2.statusCode == 200) {
        final data2 = jsonDecode(response2.body);
        final results2 = data2['results'] as List?;
        if (results2 != null && results2.isNotEmpty) {
          return _parseFdaLabel(results2.first, barcode);
        }
      }
    } catch (_) {}
    return {};
  }

  Map<String, dynamic> _parseFdaLabel(
      Map<String, dynamic> label, String barcode) {
    final openfda = label['openfda'] as Map<String, dynamic>? ?? {};

    List<String> _list(dynamic val) {
      if (val == null) return [];
      if (val is List) return val.cast<String>();
      return [val.toString()];
    }

    return {
      'barcode': barcode,
      'found': true,
      'source': 'openFDA',
      'name': (_list(openfda['brand_name']).firstOrNull ?? 'Unknown'),
      'genericName': _list(openfda['generic_name']).firstOrNull,
      'manufacturer': _list(openfda['manufacturer_name']).firstOrNull,
      'activeIngredients': _list(label['active_ingredient']),
      'ingredients': _list(label['inactive_ingredient']),
      'usages': _list(label['indications_and_usage']),
      'sideEffects': _list(label['adverse_reactions']),
      'dosage': (_list(label['dosage_and_administration']).firstOrNull ?? ''),
      'allergenWarnings': _list(label['warnings']),
      'requiresPrescription': label['product_type']?.toString().contains('PRESCRIPTION') ?? false,
      'category': _list(openfda['pharm_class_epc']).firstOrNull,
      'description': _list(label['description']).firstOrNull,
    };
  }

  Future<Map<String, dynamic>> _lookupOpenFoodFacts(String barcode) async {
    try {
      final url = '${AppConstants.openFoodFactsUrl}/$barcode.json';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 1) {
          final product = data['product'] as Map<String, dynamic>;
          final allergensStr = product['allergens_tags'] as List? ?? [];
          return {
            'barcode': barcode,
            'found': true,
            'source': 'openFoodFacts',
            'name': product['product_name'] ?? 'Unknown Product',
            'genericName': null,
            'manufacturer': product['brands'],
            'activeIngredients': [],
            'ingredients': (product['ingredients_text'] ?? '').toString().split(','),
            'usages': [],
            'sideEffects': [],
            'dosage': null,
            'allergenWarnings': allergensStr.map((e) => e.toString().replaceAll('en:', '')).toList(),
            'requiresPrescription': false,
            'category': product['categories'],
            'description': product['generic_name'],
            'imageUrl': product['image_url'],
          };
        }
      }
    } catch (_) {}
    return {};
  }

  // ── Parse barcode from MobileScanner ─────────────────────────────────────
  String? extractBarcode(BarcodeCapture capture) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return null;
    return barcodes.first.rawValue;
  }
}

extension FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
