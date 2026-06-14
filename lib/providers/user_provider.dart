import 'package:flutter/foundation.dart';
import '../data/models/user_model.dart';
import '../data/repositories/user_repository.dart';
import '../data/services/api_client.dart';

/// Provider for user state management
class UserProvider extends ChangeNotifier {
  final UserRepository _repository;

  UserModel? _user;
  UserStatsModel? _stats;
  bool _isLoading = false;
  String? _error;

  UserProvider(this._repository);

  // Getters
  UserModel? get user => _user;
  UserStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  /// Initialize - load current user if exists
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.getCurrentUser();
      if (_user != null) {
        _stats = await _repository.getUserStats();
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load user';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new user
  Future<bool> createUser(String name, String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.createUser(name, email);
      _stats = await _repository.getUserStats();
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to create user';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Refresh user stats
  Future<void> refreshStats() async {
    if (_user == null) return;

    try {
      _stats = await _repository.getUserStats(forceRefresh: true);
      notifyListeners();
    } catch (e) {
      // Silently fail for refresh
    }
  }

  /// Logout
  Future<void> logout() async {
    await _repository.clearCurrentUserId();
    _user = null;
    _stats = null;
    _error = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
