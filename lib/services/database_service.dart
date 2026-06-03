import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'seed_service.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb) {
      try {
        databaseFactory = databaseFactoryFfiWeb;
        final db = await openDatabase(
          'medmind.db',
          version: 1,
          onCreate: _onCreate,
          onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
          await db.execute('''
         ALTER TABLE reminders ADD COLUMN status TEXT DEFAULT 'pending'
         ''');
         }
        },
        );
        await _checkAndCreateTables(db);
        await SeedService.seedIfEmpty(db);
        return db;
      } catch (e) {
        debugPrint('WEB DATABASE ERROR: $e');
        debugPrint('Running in No-Database mode for Web.');
        final db = await databaseFactoryFfiWeb.openDatabase(inMemoryDatabasePath);
        await _onCreate(db, 1);
        return db;
      }
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medmind.db');

    final db = await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
    );
    await _checkAndCreateTables(db);
    await SeedService.seedIfEmpty(db);
    return db;
  }

  Future<void> _checkAndCreateTables(Database db) async {
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
    final tableNames = tables.map((t) => t['name'] as String).toList();

    if (!tableNames.contains('users')) {
      await db.execute('''
        CREATE TABLE users (
          uid TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT,
          role TEXT NOT NULL,
          phone TEXT,
          avatarUrl TEXT,
          createdAt TEXT NOT NULL,
          diseases TEXT,
          allergies TEXT,
          bloodGroup TEXT,
          age INTEGER,
          gender TEXT
        )
      ''');
    }
    if (!tableNames.contains('stores')) {
      await db.execute('''
        CREATE TABLE stores (
          id TEXT PRIMARY KEY,
          ownerId TEXT NOT NULL,
          storeName TEXT NOT NULL,
          address TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          phone TEXT,
          licenseNumber TEXT,
          logoUrl TEXT,
          isVerified INTEGER NOT NULL DEFAULT 0,
          rating REAL NOT NULL DEFAULT 0.0,
          totalReviews INTEGER NOT NULL DEFAULT 0,
          createdAt TEXT NOT NULL,
          FOREIGN KEY (ownerId) REFERENCES users (uid) ON DELETE CASCADE
        )
      ''');
    }
    if (!tableNames.contains('medicines')) {
      await db.execute('''
        CREATE TABLE medicines (
          id TEXT PRIMARY KEY,
          storeId TEXT NOT NULL,
          barcode TEXT NOT NULL,
          name TEXT NOT NULL,
          genericName TEXT,
          manufacturer TEXT,
          description TEXT,
          ingredients TEXT,
          activeIngredients TEXT,
          sideEffects TEXT,
          usages TEXT,
          allergenWarnings TEXT,
          price REAL NOT NULL,
          dosage TEXT,
          category TEXT,
          imageUrl TEXT,
          expiryDate TEXT,
          stockQuantity INTEGER NOT NULL DEFAULT 0,
          requiresPrescription INTEGER NOT NULL DEFAULT 0,
          isAvailable INTEGER NOT NULL DEFAULT 1,
          addedAt TEXT NOT NULL,
          FOREIGN KEY (storeId) REFERENCES stores (id) ON DELETE CASCADE
        )
      ''');
    }
    if (!tableNames.contains('reminders')) {
      await db.execute('''
        CREATE TABLE reminders (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          medicineName TEXT NOT NULL,
          dosage TEXT NOT NULL,
          time TEXT NOT NULL,
          isActive INTEGER NOT NULL DEFAULT 1,
          status TEXT DEFAULT 'pending',
          createdAt TEXT NOT NULL
        )
      ''');
    } else {
      final columns = await db.rawQuery('PRAGMA table_info(reminders)');
      final columnNames = columns.map((c) => c['name'] as String).toList();
      if (!columnNames.contains('status')) {
        await db.execute('ALTER TABLE reminders ADD COLUMN status TEXT DEFAULT "pending"');
      }
    }
    if (!tableNames.contains('prescriptions')) {
      await db.execute('''
        CREATE TABLE prescriptions (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          doctorName TEXT,
          date TEXT,
          notes TEXT,
          imageUrl TEXT,
          createdAt TEXT NOT NULL
        )
      ''');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── User Table ──────────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE users (
        uid TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT,
        role TEXT NOT NULL,
        phone TEXT,
        avatarUrl TEXT,
        createdAt TEXT NOT NULL,
        diseases TEXT,
        allergies TEXT,
        bloodGroup TEXT,
        age INTEGER,
        gender TEXT
      )
    ''');

    // ── Store Table ─────────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE stores (
        id TEXT PRIMARY KEY,
        ownerId TEXT NOT NULL,
        storeName TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        phone TEXT,
        licenseNumber TEXT,
        logoUrl TEXT,
        isVerified INTEGER NOT NULL DEFAULT 0,
        rating REAL NOT NULL DEFAULT 0.0,
        totalReviews INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (ownerId) REFERENCES users (uid) ON DELETE CASCADE
      )
    ''');

    // ── Medicine Table ──────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        storeId TEXT NOT NULL,
        barcode TEXT NOT NULL,
        name TEXT NOT NULL,
        genericName TEXT,
        manufacturer TEXT,
        description TEXT,
        ingredients TEXT,
        activeIngredients TEXT,
        sideEffects TEXT,
        usages TEXT,
        allergenWarnings TEXT,
        price REAL NOT NULL,
        dosage TEXT,
        category TEXT,
        imageUrl TEXT,
        expiryDate TEXT,
        stockQuantity INTEGER NOT NULL DEFAULT 0,
        requiresPrescription INTEGER NOT NULL DEFAULT 0,
        isAvailable INTEGER NOT NULL DEFAULT 1,
        addedAt TEXT NOT NULL,
        FOREIGN KEY (storeId) REFERENCES stores (id) ON DELETE CASCADE
      )
    ''');

    // ── Reminders Table ──────────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE reminders (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        medicineName TEXT NOT NULL,
        dosage TEXT NOT NULL,
        time TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        status TEXT DEFAULT 'pending',
        createdAt TEXT NOT NULL
      )
    ''');

    // ── Prescriptions Table ──────────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        doctorName TEXT,
        date TEXT,
        notes TEXT,
        imageUrl TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ── Helper methods for JSON/List ──────────────────────────────────────────
  static String? listToString(List<String>? list) =>
      list != null && list.isNotEmpty ? list.join('|') : null;

  static List<String> stringToList(String? str) =>
      str != null && str.isNotEmpty ? str.split('|') : [];

  //  ── markAsTaken ──────────────────────────────────────────
  Future<void> markAsTaken(String id) async {
    final db = await database;

    await db.update(
      'reminders',
      {'status': 'taken'},
      where: 'id = ?',
      whereArgs: [id],
    );

    debugPrint("Saved as TAKEN: $id");
  }

  //  ── markAsMissed ──────────────────────────────────────────
  Future<void> markAsMissed(String id) async {
    final db = await database;

    await db.update(
      'reminders',
      {'status': 'missed'},
      where: 'id = ?',
      whereArgs: [id],
    );

    debugPrint("Saved as MISSED: $id");
  }

  //  ── cancelReminder ──────────────────────────────────────────
  Future<void> cancelReminder(String id) async {
    final db = await database;

    await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );

    debugPrint("Alarm stopped: $id");
  }
}