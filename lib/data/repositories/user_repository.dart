import '../models/user_model.dart';
import '../services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for user data with caching
class UserRepository {
  final UserService _userService;
  static const String _userIdKey = 'current_user_id';

  UserModel? _cachedUser;
  UserStatsModel? _cachedStats;

  UserRepository(this._userService);

  /// Get current user ID from local storage
  Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  /// Save current user ID to local storage
  Future<void> saveCurrentUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
  }

  /// Clear current user ID
  Future<void> clearCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    _cachedUser = null;
    _cachedStats = null;
  }

  /// Create a new user
  Future<UserModel> createUser(String name, String email) async {
    final request = CreateUserRequest(name: name, email: email);
    final user = await _userService.createUser(request);
    await saveCurrentUserId(user.id);
    _cachedUser = user;
    return user;
  }

  /// Get current user
  Future<UserModel?> getCurrentUser({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedUser != null) {
      return _cachedUser;
    }

    final userId = await getCurrentUserId();
    if (userId == null) return null;

    _cachedUser = await _userService.getUserById(userId);
    return _cachedUser;
  }

  /// Get user stats
  Future<UserStatsModel?> getUserStats({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedStats != null) {
      return _cachedStats;
    }

    final userId = await getCurrentUserId();
    if (userId == null) return null;

    _cachedStats = await _userService.getUserStats(userId);
    return _cachedStats;
  }

  /// Clear cache
  void clearCache() {
    _cachedUser = null;
    _cachedStats = null;
  }
}
