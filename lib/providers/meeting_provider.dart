import 'package:flutter/foundation.dart';
import '../data/models/meeting_model.dart';
import '../data/repositories/meeting_repository.dart';
import '../data/services/api_client.dart';

/// Provider for meeting state management
class MeetingProvider extends ChangeNotifier {
  final MeetingRepository _repository;

  List<MeetingSummaryModel> _meetings = [];
  MeetingModel? _activeMeeting;
  MeetingModel? _currentMeetingDetails;
  CheckInPromptNotification? _pendingCheckIn;
  bool _isLoading = false;
  String? _error;

  MeetingProvider(this._repository);

  // Getters
  List<MeetingSummaryModel> get meetings => _meetings;
  MeetingModel? get activeMeeting => _activeMeeting;
  MeetingModel? get currentMeetingDetails => _currentMeetingDetails;
  CheckInPromptNotification? get pendingCheckIn => _pendingCheckIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasActiveMeeting => _activeMeeting != null;

  /// Load meetings for a user
  Future<void> loadMeetings(int userId, {bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _meetings = await _repository.getMeetings(userId, forceRefresh: forceRefresh);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load meetings';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start a new meeting
  Future<MeetingModel?> startMeeting(String title, int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activeMeeting = await _repository.startMeeting(title, userId);

      // Subscribe to WebSocket updates
      await _repository.subscribeToMeeting(
        _activeMeeting!.id,
        onCheckInPrompt: _handleCheckInPrompt,
        onMeetingUpdate: _handleMeetingUpdate,
      );

      _isLoading = false;
      notifyListeners();
      return _activeMeeting;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to start meeting';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Get meeting details
  Future<MeetingModel?> getMeetingDetails(int meetingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentMeetingDetails = await _repository.getMeetingById(meetingId);
      _isLoading = false;
      notifyListeners();
      return _currentMeetingDetails;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to load meeting details';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Record a check-in
  Future<bool> checkIn(AttentionLevelApi level, {String? note}) async {
    if (_activeMeeting == null) return false;

    try {
      _activeMeeting = await _repository.checkIn(
        _activeMeeting!.id,
        level,
        note: note,
      );
      _pendingCheckIn = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to record check-in';
      notifyListeners();
      return false;
    }
  }

  /// End the active meeting
  Future<MeetingModel?> endMeeting() async {
    if (_activeMeeting == null) return null;

    _isLoading = true;
    notifyListeners();

    try {
      final meetingId = _activeMeeting!.id;
      final endedMeeting = await _repository.endMeeting(meetingId);

      // Unsubscribe from WebSocket
      _repository.unsubscribeFromMeeting(meetingId);

      _activeMeeting = null;
      _pendingCheckIn = null;
      _currentMeetingDetails = endedMeeting;
      _isLoading = false;
      notifyListeners();
      return endedMeeting;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to end meeting';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Dismiss pending check-in
  void dismissCheckIn() {
    _pendingCheckIn = null;
    notifyListeners();
  }

  /// Handle WebSocket check-in prompt
  void _handleCheckInPrompt(CheckInPromptNotification prompt) {
    _pendingCheckIn = prompt;
    notifyListeners();
  }

  /// Handle WebSocket meeting update
  void _handleMeetingUpdate(MeetingModel meeting) {
    if (_activeMeeting?.id == meeting.id) {
      _activeMeeting = meeting;
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all state
  void clear() {
    if (_activeMeeting != null) {
      _repository.unsubscribeFromMeeting(_activeMeeting!.id);
    }
    _meetings = [];
    _activeMeeting = null;
    _currentMeetingDetails = null;
    _pendingCheckIn = null;
    _error = null;
    notifyListeners();
  }
}
