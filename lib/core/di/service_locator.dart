import '../../data/repositories/meeting_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/api_client.dart';
import '../../data/services/meeting_service.dart';
import '../../data/services/user_service.dart';
import '../../data/services/websocket_service.dart';
import '../../providers/meeting_provider.dart';
import '../../providers/user_provider.dart';

/// Simple service locator for dependency injection
class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Services
  late final ApiClient apiClient;
  late final UserService userService;
  late final MeetingService meetingService;
  late final WebSocketService webSocketService;

  // Repositories
  late final UserRepository userRepository;
  late final MeetingRepository meetingRepository;

  // Providers
  late final UserProvider userProvider;
  late final MeetingProvider meetingProvider;

  bool _initialized = false;

  /// Initialize all services
  void init() {
    if (_initialized) return;

    // Initialize services
    apiClient = ApiClient();
    userService = UserService(apiClient);
    meetingService = MeetingService(apiClient);
    webSocketService = WebSocketService();

    // Initialize repositories
    userRepository = UserRepository(userService);
    meetingRepository = MeetingRepository(meetingService, webSocketService);

    // Initialize providers
    userProvider = UserProvider(userRepository);
    meetingProvider = MeetingProvider(meetingRepository);

    _initialized = true;
  }

  /// Dispose all services
  void dispose() {
    apiClient.dispose();
    webSocketService.dispose();
  }
}

/// Global instance
final sl = ServiceLocator();
