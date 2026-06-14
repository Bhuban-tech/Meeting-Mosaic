import '../../core/config/api_config.dart';
import '../models/user_model.dart';
import 'api_client.dart';

/// Service for user-related API calls
class UserService {
  final ApiClient _client;

  UserService(this._client);

  /// Create a new user
  Future<UserModel> createUser(CreateUserRequest request) async {
    final response = await _client.post(
      ApiConfig.users,
      body: request.toJson(),
    );
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  /// Get user by ID
  Future<UserModel> getUserById(int id) async {
    final response = await _client.get(ApiConfig.userById(id));
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  /// Get user stats (AVG FOCUS / MEETINGS / HOURS)
  Future<UserStatsModel> getUserStats(int id) async {
    final response = await _client.get(ApiConfig.userStats(id));
    return UserStatsModel.fromJson(response as Map<String, dynamic>);
  }
}
