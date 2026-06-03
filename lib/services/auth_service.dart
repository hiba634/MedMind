import 'package:shared_preferences/shared_preferences.dart';
import 'package:medmind/models/models.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  UserModel? _cachedUser;

  // ── Session Management ───────────────────────────────────────────────────
  static const String _sessionKey = 'current_user_uid';

  Future<void> _saveSession(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, uid);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _cachedUser = null;
  }

  Future<String?> _getSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  // Used by main.dart and gates
  UserModel? get currentUser => _cachedUser;

  // Emulate Firebase auth state changes
  Stream<UserModel?> get authStateChanges async* {
    yield await getInitialUser();
  }

  Future<UserModel?> getInitialUser() async {
    final uid = await _getSession();
    if (uid == null) return null;
    _cachedUser = await getUserProfile(uid);
    return _cachedUser;
  }

  // ── Sign Up ──────────────────────────────────────────────────────────────
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    final db = await DatabaseService().database;

    // Check if user exists
    final check = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (check.isNotEmpty) throw Exception('Email already registered');

    final uid = DateTime.now().millisecondsSinceEpoch.toString(); // Simple local UID

    final userMap = {
      'uid': uid,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'createdAt': DateTime.now().toIso8601String(),
    };

    await db.insert('users', userMap);
    await _saveSession(uid);
    
    _cachedUser = UserModel.fromMap(userMap);
    return _cachedUser!;
  }

  // ── Sign In ──────────────────────────────────────────────────────────────
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final db = await DatabaseService().database;

    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (results.isEmpty) throw Exception('Invalid email or password');

    final userMap = Map<String, dynamic>.from(results.first);
    final user = UserModel.fromMap(userMap);
    
    await _saveSession(user.uid);
    _cachedUser = user;
    return user;
  }

  // ── Sign Out ─────────────────────────────────────────────────────────────
  Future<void> signOut() async => _clearSession();

  // ── Get User Profile ─────────────────────────────────────────────────────
  Future<UserModel?> getUserProfile(String uid) async {
    final db = await DatabaseService().database;
    final results = await db.query('users', where: 'uid = ?', whereArgs: [uid]);

    if (results.isEmpty) return null;

    final map = Map<String, dynamic>.from(results.first);
    // Handle JSON lists from DB
    map['diseases'] = DatabaseService.stringToList(map['diseases'] as String?);
    map['allergies'] = DatabaseService.stringToList(map['allergies'] as String?);

    return UserModel.fromMap(map);
  }

  // ── Update User Profile ──────────────────────────────────────────────────
  Future<void> updateUserProfile(UserModel user) async {
    final db = await DatabaseService().database;

    final map = user.toMap();
    // Convert lists to strings for SQLite
    map['diseases'] = DatabaseService.listToString(user.diseases);
    map['allergies'] = DatabaseService.listToString(user.allergies);
    // Remove password from update if user.toMap() doesn't have it (Models usually don't)
    // Actually, I'll just update the health fields
    
    await db.update(
      'users',
      map,
      where: 'uid = ?',
      whereArgs: [user.uid],
    );
    _cachedUser = user;
  }

  // ── Reset Password (Local Override) ──────────────────────────────────────
  Future<void> resetPassword(String email) async {
    // In local only mode, we just check if it exists or throw
    final db = await DatabaseService().database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isEmpty) throw Exception('Email not found');
  }
}
