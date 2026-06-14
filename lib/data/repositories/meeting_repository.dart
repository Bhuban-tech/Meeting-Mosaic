import '../models/meeting_model.dart';
import '../services/meeting_service.dart';
import '../services/websocket_service.dart';

/// Repository for meeting data
class MeetingRepository {
  final MeetingService _meetingService;
  final WebSocketService _webSocketService;

  List<MeetingSummaryModel>? _cachedMeetings;
  MeetingModel? _activeMeeting;

  MeetingRepository(this._meetingService, this._webSocketService);

  /// Get active meeting
  MeetingModel? get activeMeeting => _activeMeeting;

  /// Start a new meeting
  Future<MeetingModel> startMeeting(String title, int userId) async {
    final request = CreateMeetingRequest(title: title, userId: userId);
    _activeMeeting = await _meetingService.createMeeting(request);
    _cachedMeetings = null; // Invalidate cache
    return _activeMeeting!;
  }

  /// Get all meetings for a user
  Future<List<MeetingSummaryModel>> getMeetings(
    int userId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedMeetings != null) {
      return _cachedMeetings!;
    }

    _cachedMeetings = await _meetingService.getMeetingsByUserId(userId);
    return _cachedMeetings!;
  }

  /// Get meeting by ID
  Future<MeetingModel> getMeetingById(int id) async {
    return await _meetingService.getMeetingById(id);
  }

  /// Record a check-in
  Future<MeetingModel> checkIn(
    int meetingId,
    AttentionLevelApi level, {
    String? note,
  }) async {
    final request = CheckInRequest(level: level, note: note);
    final meeting = await _meetingService.checkIn(meetingId, request);
    if (_activeMeeting?.id == meetingId) {
      _activeMeeting = meeting;
    }
    return meeting;
  }

  /// End a meeting
  Future<MeetingModel> endMeeting(int id) async {
    final meeting = await _meetingService.endMeeting(id);
    if (_activeMeeting?.id == id) {
      _activeMeeting = null;
    }
    _cachedMeetings = null; // Invalidate cache
    return meeting;
  }

  /// Subscribe to meeting updates via WebSocket
  Future<void> subscribeToMeeting(
    int meetingId, {
    void Function(CheckInPromptNotification)? onCheckInPrompt,
    void Function(MeetingModel)? onMeetingUpdate,
  }) async {
    if (!_webSocketService.isConnected) {
      await _webSocketService.connect();
    }

    if (onCheckInPrompt != null) {
      _webSocketService.subscribeToCheckInPrompts(meetingId, onCheckInPrompt);
    }

    if (onMeetingUpdate != null) {
      _webSocketService.subscribeToMeetingUpdates(meetingId, (meeting) {
        if (_activeMeeting?.id == meetingId) {
          _activeMeeting = meeting;
        }
        onMeetingUpdate(meeting);
      });
    }
  }

  /// Unsubscribe from meeting updates
  void unsubscribeFromMeeting(int meetingId) {
    _webSocketService.unsubscribeFromMeeting(meetingId);
  }

  /// Clear cache
  void clearCache() {
    _cachedMeetings = null;
    _activeMeeting = null;
  }
}
