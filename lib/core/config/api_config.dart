/// API Configuration
class ApiConfig {
  ApiConfig._();

  // Base URL - change this for production
  static const String baseUrl = 'http://192.168.18.50:8080'; // Android emulator
  // static const String baseUrl = 'http://localhost:8080'; // iOS simulator
  // static const String baseUrl = 'https://your-api.com'; // Production

  // WebSocket URL
  static const String wsUrl = '$baseUrl/ws';

  // API Endpoints
  static const String users = '/api/users';
  static String userById(int id) => '/api/users/$id';
  static String userStats(int id) => '/api/users/$id/stats';

  static const String meetings = '/api/meetings';
  static String meetingById(int id) => '/api/meetings/$id';
  static String meetingCheckins(int id) => '/api/meetings/$id/checkins';
  static String meetingEnd(int id) => '/api/meetings/$id/end';
  static String meetingCheckinPrompt(int id) => '/api/meetings/$id/checkins/prompt';

  // WebSocket Topics
  static String topicMeetingCheckin(int id) => '/topic/meetings/$id/checkin';
  static String topicMeetingUpdates(int id) => '/topic/meetings/$id/updates';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
