import 'package:hive_flutter/hive_flutter.dart';

class LocalAuthService {
  static Box get _usersBox => Hive.box('users');
  static Box get _currentBox => Hive.box('current_user');

  /// Create a local user and automatically set as current logged in user.
  /// Returns userId
  static Future<String> signupLocal({
    required String name,
    required String email,
    required String password,
  }) async {
    final userId = DateTime.now().microsecondsSinceEpoch.toString();
    final userMap = {
      'id': userId,
      'name': name,
      'email': email,
      'password': password, // for demo; in production, hash it
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _usersBox.put(userId, userMap);
    await _currentBox.put('userId', userId);
    return userId;
  }

  /// Login by email and password. Returns user map or null.
  static Map<String, dynamic>? loginLocal({
    required String email,
    required String password,
  }) {
    for (final k in _usersBox.keys) {
      final user = Map<String, dynamic>.from(_usersBox.get(k));
      if (user['email'] == email && user['password'] == password) {
        _currentBox.put('userId', user['id']);
        return user;
      }
    }
    return null;
  }

  static Future<void> logout() async {
    await _currentBox.delete('userId');
  }

  static Map<String, dynamic>? getCurrentUser() {
    final userId = _currentBox.get('userId');
    if (userId == null) return null;
    final u = _usersBox.get(userId);
    return u == null ? null : Map<String, dynamic>.from(u);
  }

  // Sync method usable at app start
  static Map<String, dynamic>? getCurrentUserSync() {
    if (!Hive.isBoxOpen('current_user') || !Hive.isBoxOpen('users')) return null;
    final userId = Hive.box('current_user').get('userId');
    if (userId == null) return null;
    final u = Hive.box('users').get(userId);
    return u == null ? null : Map<String, dynamic>.from(u);
  }

  // -------------------------
  // Prediction storage helpers
  // -------------------------
  static Future<void> savePredictionForUser({
    required String userId,
    required String label,
    required double confidence,
    required String imagePath,
  }) async {
    final boxName = 'predictions_$userId';
    if (!Hive.isBoxOpen(boxName)) await Hive.openBox(boxName);
    final box = Hive.box(boxName);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final record = {
      'id': id,
      'label': label,
      'confidence': confidence,
      'imagePath': imagePath,
      'dateTime': DateTime.now().toIso8601String(),
    };
    await box.put(id, record);
  }

  static List<Map<String, dynamic>> getPredictionsForUser(String userId) {
    final boxName = 'predictions_$userId';
    if (!Hive.isBoxOpen(boxName)) return [];
    final box = Hive.box(boxName);
    return box.keys
        .map((k) => Map<String, dynamic>.from(box.get(k)))
        .toList()
        .reversed
        .toList();
  }

  static Future<void> deletePrediction(String userId, String predictionId) async {
    final boxName = 'predictions_$userId';
    if (!Hive.isBoxOpen(boxName)) return;
    await Hive.box(boxName).delete(predictionId);
  }
}
