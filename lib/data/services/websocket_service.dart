import 'dart:async';
import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../../core/config/api_config.dart';
import '../models/meeting_model.dart';

/// Service for WebSocket connections using STOMP
class WebSocketService {
  StompClient? _client;
  final Map<String, StompUnsubscribe> _subscriptions = {};
  final _connectionController = StreamController<bool>.broadcast();

  /// Stream of connection status
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Check if connected
  bool get isConnected => _client?.connected ?? false;

  /// Connect to WebSocket server
  Future<void> connect() async {
    if (_client?.connected == true) return;

    final completer = Completer<void>();

    _client = StompClient(
      config: StompConfig.sockJS(
        url: ApiConfig.wsUrl,
        onConnect: (frame) {
          _connectionController.add(true);
          if (!completer.isCompleted) completer.complete();
        },
        onDisconnect: (frame) {
          _connectionController.add(false);
        },
        onWebSocketError: (error) {
          _connectionController.add(false);
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        onStompError: (frame) {
          _connectionController.add(false);
          if (!completer.isCompleted) {
            completer.completeError(Exception(frame.body));
          }
        },
        reconnectDelay: const Duration(seconds: 5),
        heartbeatIncoming: const Duration(seconds: 4),
        heartbeatOutgoing: const Duration(seconds: 4),
      ),
    );

    _client!.activate();

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw Exception('WebSocket connection timeout'),
    );
  }

  /// Disconnect from WebSocket server
  void disconnect() {
    _subscriptions.forEach((_, unsubscribe) => unsubscribe());
    _subscriptions.clear();
    _client?.deactivate();
    _client = null;
  }

  /// Subscribe to check-in prompts for a meeting
  void subscribeToCheckInPrompts(
    int meetingId,
    void Function(CheckInPromptNotification) onPrompt,
  ) {
    final topic = ApiConfig.topicMeetingCheckin(meetingId);
    _subscribe(topic, (frame) {
      if (frame.body != null) {
        final data = jsonDecode(frame.body!) as Map<String, dynamic>;
        onPrompt(CheckInPromptNotification.fromJson(data));
      }
    });
  }

  /// Subscribe to meeting updates
  void subscribeToMeetingUpdates(
    int meetingId,
    void Function(MeetingModel) onUpdate,
  ) {
    final topic = ApiConfig.topicMeetingUpdates(meetingId);
    _subscribe(topic, (frame) {
      if (frame.body != null) {
        final data = jsonDecode(frame.body!) as Map<String, dynamic>;
        onUpdate(MeetingModel.fromJson(data));
      }
    });
  }

  /// Unsubscribe from a topic
  void unsubscribe(String topic) {
    _subscriptions[topic]?.call();
    _subscriptions.remove(topic);
  }

  /// Unsubscribe from meeting topics
  void unsubscribeFromMeeting(int meetingId) {
    unsubscribe(ApiConfig.topicMeetingCheckin(meetingId));
    unsubscribe(ApiConfig.topicMeetingUpdates(meetingId));
  }

  /// Generic subscribe method
  void _subscribe(String topic, void Function(StompFrame) callback) {
    if (_client?.connected != true) {
      throw Exception('WebSocket not connected');
    }

    // Unsubscribe if already subscribed
    _subscriptions[topic]?.call();

    final unsubscribe = _client!.subscribe(
      destination: topic,
      callback: callback,
    );

    _subscriptions[topic] = unsubscribe;
  }

  /// Dispose resources
  void dispose() {
    disconnect();
    _connectionController.close();
  }
}
