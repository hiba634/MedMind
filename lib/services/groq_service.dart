import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/models.dart';

class GroqService {
  static final GroqService _instance = GroqService._internal();
  factory GroqService() => _instance;
  GroqService._internal();

  // ── Core API call ─────────────────────────────────────────────────────────
  Future<String> _chat(String systemPrompt, String userMessage) async {
    final response = await http.post(
      Uri.parse(AppConstants.groqBaseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.groqApiKey}',
      },
      body: jsonEncode({
        'model': AppConstants.groqModel,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
        'max_tokens': 1024,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Groq API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'] as String;
  }

  // ── Explain medicine to normal user ─────────────────────────────────────
  Future<String> explainMedicine({
    required MedicineModel medicine,
    required UserModel user,
  }) async {
    final allergyMatches = medicine.checkAllergiesFor(user.allergies);
    final hasAllergy = allergyMatches.isNotEmpty;

    final systemPrompt = '''
You are MedMind AI, a compassionate and knowledgeable medical assistant.
Your job is to explain medicines in simple, human-friendly language.
- Always mention if the medicine could cause an allergy or interact with the user's conditions.
- Be warm, clear, and reassuring.
- Use bullet points when listing side effects or ingredients.
- Never give a diagnosis. Recommend consulting a doctor when relevant.
- Keep response concise (max 250 words).
${hasAllergy ? '⚠️ IMPORTANT: This medicine contains ingredients the user is ALLERGIC to. Warn them strongly but calmly.' : ''}
''';

    final userMessage = '''
Medicine: ${medicine.name} (${medicine.genericName ?? 'no generic name'})
Manufacturer: ${medicine.manufacturer ?? 'Unknown'}
Active Ingredients: ${medicine.activeIngredients.join(', ')}
All Ingredients: ${medicine.ingredients.join(', ')}
What it treats: ${medicine.usages.join(', ')}
Side effects: ${medicine.sideEffects.join(', ')}
Allergen warnings on label: ${medicine.allergenWarnings.join(', ')}
Price: PKR ${medicine.price}
Requires Prescription: ${medicine.requiresPrescription ? 'Yes' : 'No'}

User Profile:
- Name: ${user.name}
- Known Diseases: ${user.diseases.isEmpty ? 'None specified' : user.diseases.join(', ')}
- Known Allergies: ${user.allergies.isEmpty ? 'None' : user.allergies.join(', ')}
${hasAllergy ? '- ⚠️ ALLERGY MATCH FOUND with: ${allergyMatches.join(', ')}' : ''}

Please give a friendly, humanized explanation of this medicine for this specific user.
''';

    return _chat(systemPrompt, userMessage);
  }

  // ── Explain medicine from barcode lookup (no store data) ─────────────────
  Future<String> explainMedicineFromBarcode({
    required String barcode,
    required Map<String, dynamic> fdaData,
    required UserModel user,
  }) async {
    final systemPrompt = '''
You are MedMind AI, a compassionate medical AI assistant.
The user scanned a medicine barcode. Use the FDA/product data provided to explain this medicine clearly.
- Write in simple, everyday language a patient would understand.
- Highlight allergy risks prominently if any of the user's allergies match.
- Recommend consulting a pharmacist or doctor for dosage specifics.
- Max 300 words. Use friendly bullet points.
''';

    final userMessage = '''
Barcode: $barcode
FDA/Product Data: ${jsonEncode(fdaData)}

User Profile:
- Known Diseases: ${user.diseases.isEmpty ? 'None' : user.diseases.join(', ')}
- Known Allergies: ${user.allergies.isEmpty ? 'None' : user.allergies.join(', ')}

Explain what this medicine is, what it's for, and whether it's safe for this user.
''';

    return _chat(systemPrompt, userMessage);
  }

  // ── Search query help ─────────────────────────────────────────────────────
  Future<String> helpFindMedicine({
    required String query,
    required UserModel user,
    required List<MedicineModel> nearbyMedicines,
  }) async {
    final systemPrompt = '''
You are MedMind AI, helping patients find the right medicine.
From the list of nearby available medicines, suggest the most appropriate one(s) for the user's query.
Consider their allergies and diseases. If a suggested medicine might cause allergy, warn them.
Be warm, clear, and always recommend consulting a doctor.
Max 200 words.
''';

    final medList = nearbyMedicines
        .map((m) =>
            '- ${m.name} | PKR ${m.price} | Treats: ${m.usages.join(', ')} | Allergens: ${m.allergenWarnings.join(', ')}')
        .join('\n');

    final userMessage = '''
User query: "$query"
User diseases: ${user.diseases.join(', ')}
User allergies: ${user.allergies.join(', ')}

Available nearby medicines:
$medList

Please suggest the best option(s) and explain briefly.
''';

    return _chat(systemPrompt, userMessage);
  }

  // ── Enrich medicine data for dispenser ───────────────────────────────────
  Future<Map<String, dynamic>> enrichMedicineData({
    required String barcode,
    required Map<String, dynamic> rawData,
  }) async {
    final systemPrompt = '''
You are a pharmaceutical data assistant. 
Given raw medicine data from a barcode scan, extract and structure the following fields as JSON ONLY (no markdown, no explanation):
{
  "name": "...",
  "genericName": "...",
  "manufacturer": "...",
  "description": "...",
  "ingredients": [...],
  "activeIngredients": [...],
  "sideEffects": [...],
  "usages": [...],
  "allergenWarnings": [...],
  "dosage": "...",
  "category": "...",
  "requiresPrescription": true/false
}
If a field cannot be determined, use null or an empty array.
''';

    final userMessage = 'Raw barcode data: ${jsonEncode(rawData)}';
    final raw = await _chat(systemPrompt, userMessage);

    try {
      final cleaned = raw
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (_) {
      return {'name': 'Unknown Medicine', 'description': raw};
    }
  }

  // ── Parse prescription text into structured JSON ─────────────────────────
  Future<String> parsePrescription(String text) async {
    final systemPrompt = '''
You are an AI medical assistant. You are given a text prescription. Your task is to extract:
1. Medicine Name
2. Dosage (e.g. 500mg, 1 tablet, 1 spoon)
3. Timing in 24-hour format "HH:mm" (e.g. 08:00, 14:00, 20:00). 
   - Morning/Breakfast: 08:00
   - Afternoon/Lunch: 14:00
   - Evening/Dinner/Night: 20:00 / 21:00
   - Thrice daily: 08:00, 14:00, 20:00
   - Twice daily: 08:00, 20:00

Return ONLY a valid JSON array of objects, each containing:
"medicineName": string
"dosage": string
"time": string (format: HH:mm)

Example Response:
[
  {"medicineName": "Panadol", "dosage": "1 tablet", "time": "08:00"},
  {"medicineName": "Panadol", "dosage": "1 tablet", "time": "20:00"}
]
''';

    final userMessage = 'Parse this prescription text and return the JSON array of medications: \n"$text"';
    return _chat(systemPrompt, userMessage);
  }

  // ── Parse prescription image using Vision AI model ────────────────────────
  Future<String> parsePrescriptionImage(String base64Image) async {
    final systemPrompt = '''
You are an AI medical assistant. You are given a prescription image. Your task is to read the image and extract:
1. Doctor Name (if visible, otherwise return null or "Unknown Doctor")
2. List of Medications, each containing:
   - Medicine Name
   - Dosage (e.g. 500mg, 1 tablet, 1 spoon)
   - Timing in 24-hour format "HH:mm" (e.g. 08:00, 14:00, 20:00).
     - Morning/Breakfast: 08:00
     - Afternoon/Lunch: 14:00
     - Evening/Dinner/Night: 20:00 / 21:00
     - Thrice daily: 08:00, 14:00, 20:00
     - Twice daily: 08:00, 20:00

Return ONLY a valid JSON object of the following format (NO conversational text, NO markdown code formatting blocks):
{
  "doctorName": "Doctor Name Here or null",
  "medications": [
    {"medicineName": "Panadol", "dosage": "1 tablet", "time": "08:00"},
    {"medicineName": "Panadol", "dosage": "1 tablet", "time": "20:00"}
  ]
}
''';

    final response = await http.post(
      Uri.parse(AppConstants.groqBaseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AppConstants.groqApiKey}',
      },
      body: jsonEncode({
        'model': 'meta-llama/llama-4-scout-17b-16e-instruct',
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'text',
                'text': systemPrompt,
              },
              {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:image/jpeg;base64,$base64Image',
                },
              },
            ],
          },
        ],
        'max_tokens': 1024,
        'temperature': 0.1,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Groq API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'] as String;
  }
}
