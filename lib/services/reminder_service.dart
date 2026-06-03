import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:medmind/models/models.dart';
import 'database_service.dart';
import 'groq_service.dart';
import 'notification_service.dart';
import 'dart:convert';
import 'dart:typed_data';

class ReminderService {
  static final ReminderService _instance = ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  Timer? _alarmTimer;
  final _alarmStreamController = StreamController<ReminderModel>.broadcast();
  Stream<ReminderModel> get onAlarmTriggered => _alarmStreamController.stream;

  // Track triggered reminders for a specific minute to avoid duplicate triggers
  final Map<String, String> _lastTriggeredTimes = {};
  static int _idCounter = 0;

  // ── Reminders CRUD ─────────────────────────────────────────────────────────
  Future<ReminderModel> addReminder(ReminderModel reminder) async {
    final db = await DatabaseService().database;
    final id = '${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';

    final r = ReminderModel(
      id: id,
      userId: reminder.userId,
      medicineName: reminder.medicineName,
      dosage: reminder.dosage,
      time: reminder.time,
      isActive: reminder.isActive,
      createdAt: DateTime.now(),
    );

    await db.insert('reminders', r.toMap());
    
    // Schedule native alarm
    await NotificationService().scheduleReminder(r);
    
    return r;
  }

  Future<ReminderModel?> getReminderById(String id) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return ReminderModel.fromMap(results.first);
  }

  Future<List<ReminderModel>> getReminders(String userId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'reminders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'time ASC',
    );
    return results.map((m) => ReminderModel.fromMap(m)).toList();
  }

  Future<void> toggleReminder(String id, bool isActive) async {
    final db = await DatabaseService().database;
    await db.update(
      'reminders',
      {'isActive': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );

    // Cancel or schedule native alarm
    final r = await getReminderById(id);
    if (r != null) {
      if (isActive) {
        await NotificationService().scheduleReminder(r);
      } else {
        await NotificationService().cancelReminder(r);
      }
    }
  }

  Future<void> deleteReminder(String id) async {
    final r = await getReminderById(id);
    if (r != null) {
      // Cancel native alarm
      await NotificationService().cancelReminder(r);
    }

    final db = await DatabaseService().database;
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  // ── Prescriptions CRUD ─────────────────────────────────────────────────────
  Future<PrescriptionModel> addPrescription(PrescriptionModel prescription) async {
    final db = await DatabaseService().database;
    final id = '${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';

    final p = PrescriptionModel(
      id: id,
      userId: prescription.userId,
      doctorName: prescription.doctorName,
      date: prescription.date,
      notes: prescription.notes,
      imageUrl: prescription.imageUrl,
      createdAt: DateTime.now(),
    );

    await db.insert('prescriptions', p.toMap());
    return p;
  }

  Future<List<PrescriptionModel>> getPrescriptions(String userId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'prescriptions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return results.map((m) => PrescriptionModel.fromMap(m)).toList();
  }

  Future<void> deletePrescription(String id) async {
    final db = await DatabaseService().database;
    await db.delete('prescriptions', where: 'id = ?', whereArgs: [id]);
  }

  // ── Alarm Engine ───────────────────────────────────────────────────────────
  void startAlarmEngine(String userId) {
    _alarmTimer?.cancel();
    debugPrint('ReminderService: Starting Alarm Engine for user $userId...');
    
    _alarmTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      final now = DateTime.now();
      final currentHour = now.hour.toString().padLeft(2, '0');
      final currentMinute = now.minute.toString().padLeft(2, '0');
      final currentTimeStr = '$currentHour:$currentMinute';
      
      // Get all active reminders for user
      final list = await getReminders(userId);
      debugPrint('ReminderService [Diagnostics]: Checking ${list.length} reminders @ $currentTimeStr');
      
      for (var reminder in list) {
        debugPrint('ReminderService [Diagnostics]: Reminder: "${reminder.medicineName}" (Time: ${reminder.time}, Active: ${reminder.isActive})');
        if (!reminder.isActive) continue;
        
        if (reminder.time == currentTimeStr) {
          final todayKey = '${now.year}-${now.month}-${now.day} $currentTimeStr';
          if (_lastTriggeredTimes[reminder.id] != todayKey) {
            _lastTriggeredTimes[reminder.id] = todayKey;
            _alarmStreamController.add(reminder);
            debugPrint('ReminderService: 🚨 SUCCESS! Alarm triggered for ${reminder.medicineName}');
          }
        }
      }
    });
  }

  void stopAlarmEngine() {
    _alarmTimer?.cancel();
    _alarmTimer = null;
    debugPrint('ReminderService: Stopped Alarm Engine.');
  }

  // ── AI Prescription Parser ─────────────────────────────────────────────────
  Future<List<Map<String, String>>> parsePrescriptionText(String text) async {
    try {
      final rawResponse = await GroqService().parsePrescription(text);

      // Groq Service returns text. We try to find the JSON array inside it.
      final startIdx = rawResponse.indexOf('[');
      final endIdx = rawResponse.lastIndexOf(']');
      if (startIdx != -1 && endIdx != -1) {
        final jsonStr = rawResponse.substring(startIdx, endIdx + 1);
        final List parsed = jsonDecode(jsonStr);
        return parsed.map((e) => {
          'medicineName': e['medicineName']?.toString() ?? '',
          'dosage': e['dosage']?.toString() ?? '',
          'time': e['time']?.toString() ?? '',
        }).toList();
      }
    } catch (e) {
      debugPrint('ReminderService: Failed to parse prescription using AI: $e');
    }

    // Fallback: simple offline regex parser
    return _fallbackParseText(text);
  }

  List<Map<String, String>> _fallbackParseText(String text) {
    final List<Map<String, String>> result = [];
    final lines = text.split('\n');
    
    // Find times like "08:00" dynamically in the text using regex
    final RegExp timeRegex = RegExp(r'\b\d{2}:\d{2}\b');
    final List<String> extractedTimes = timeRegex.allMatches(text)
        .map((m) => m.group(0)!)
        .toList();

    for (var line in lines) {
      final l = line.toLowerCase();
      
      // Check for supported medicines in the fallback database
      final List<String> medicinesFound = [];
      if (l.contains('panadol') || l.contains('paracetamol')) medicinesFound.add('Panadol');
      if (l.contains('arinac')) medicinesFound.add('Arinac');
      if (l.contains('rigix') || l.contains('cetirizine')) medicinesFound.add('Rigix');
      if (l.contains('augmentin')) medicinesFound.add('Augmentin');

      if (medicinesFound.isNotEmpty) {
        for (var med in medicinesFound) {
          if (extractedTimes.isNotEmpty) {
            // If explicit times are found in the prescription, use them
            for (var time in extractedTimes) {
              result.add({
                'medicineName': med,
                'dosage': '1 Tablet',
                'time': time,
              });
            }
          } else {
            // Default timings based on medicine
            if (med == 'Panadol') {
              result.add({'medicineName': 'Panadol', 'dosage': '1 Tablet', 'time': '08:00'});
              result.add({'medicineName': 'Panadol', 'dosage': '1 Tablet', 'time': '20:00'});
            } else if (med == 'Arinac') {
              result.add({'medicineName': 'Arinac', 'dosage': '1 Tablet', 'time': '08:00'});
              result.add({'medicineName': 'Arinac', 'dosage': '1 Tablet', 'time': '14:00'});
            } else if (med == 'Rigix') {
              result.add({'medicineName': 'Rigix', 'dosage': '1 Tablet', 'time': '21:00'});
            } else if (med == 'Augmentin') {
              result.add({'medicineName': 'Augmentin', 'dosage': '625mg', 'time': '08:00'});
              result.add({'medicineName': 'Augmentin', 'dosage': '625mg', 'time': '20:00'});
            }
          }
        }
      }
    }
    
    if (result.isEmpty) {
      if (extractedTimes.isNotEmpty) {
        for (var time in extractedTimes) {
          result.add({
            'medicineName': 'Prescribed Medicine',
            'dosage': '1 Dose',
            'time': time,
          });
        }
      } else {
        result.add({
          'medicineName': 'Prescribed Medicine',
          'dosage': '1 Dose',
          'time': '08:00',
        });
      }
    }
    return result;
  }

  // ── AI Vision Prescription Parser ──────────────────────────────────────────
  Future<Map<String, dynamic>> parsePrescriptionBytes(Uint8List imageBytes) async {
    String rawResponse = '';
    String? doctor;

    try {
      final base64Image = base64Encode(imageBytes);
      rawResponse = await GroqService().parsePrescriptionImage(base64Image);
      debugPrint('ReminderService [Vision AI Raw]: $rawResponse');

      // Try to find JSON object in the response
      final startIdx = rawResponse.indexOf('{');
      final endIdx = rawResponse.lastIndexOf('}');
      if (startIdx != -1 && endIdx != -1) {
        final jsonStr = rawResponse.substring(startIdx, endIdx + 1);
        final Map<String, dynamic> parsed = jsonDecode(jsonStr);
        doctor = parsed['doctorName']?.toString();
        final List medsRaw = parsed['medications'] as List? ?? [];

        final List<Map<String, String>> medications = medsRaw.map((e) => {
          'medicineName': e['medicineName']?.toString() ?? 'Prescribed Drug',
          'dosage': e['dosage']?.toString() ?? '1 Dose',
          'time': e['time']?.toString() ?? '08:00',
        }).toList();

        // If medications found from JSON, return them directly
        if (medications.isNotEmpty) {
          return {
            'doctorName': doctor,
            'medications': medications,
          };
        }
      }
    } catch (e) {
      debugPrint('ReminderService: Vision AI JSON parse failed: $e');
    }

    // Fallback: use raw text from vision AI with text-based parser
    // (Vision AI often describes the prescription in plain text even if JSON fails)
    debugPrint('ReminderService: Falling back to text parser on vision AI response...');
    if (rawResponse.isNotEmpty) {
      try {
        final fallbackMeds = await parsePrescriptionText(rawResponse);
        if (fallbackMeds.isNotEmpty) {
          return {
            'doctorName': doctor,
            'medications': fallbackMeds,
          };
        }
      } catch (e) {
        debugPrint('ReminderService: Text fallback also failed: $e');
      }
    }

    // Last resort: return one generic reminder so user is not left with nothing
    return {
      'doctorName': doctor,
      'medications': <Map<String, String>>[
        {
          'medicineName': 'Prescribed Medicine',
          'dosage': '1 Dose',
          'time': '08:00',
        }
      ],
    };
  }

  // ── History logs ──────────────────────────────────────────────────────────
  Future<List<ReminderModel>> getHistoryReminders(String userId) async {
    final db = await DatabaseService().database;
    final results = await db.query(
      'reminders',
      where: 'userId = ? AND status != ?',
      whereArgs: [userId, 'pending'],
      orderBy: 'createdAt DESC',
    );
    return results.map((m) => ReminderModel.fromMap(m)).toList();
  }

  Future<void> updateReminderStatus(String id, String status) async {
    final db = await DatabaseService().database;
    await db.update(
      'reminders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
