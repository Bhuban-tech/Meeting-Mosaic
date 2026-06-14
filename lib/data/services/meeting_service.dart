import '../../core/config/api_config.dart';
import '../models/meeting_model.dart';
import 'api_client.dart';

/// Service for meeting-related API calls
class MeetingService {
  final ApiClient _client;

  MeetingService(this._client);

  /// Start a new meeting
  Future<MeetingModel> createMeeting(CreateMeetingRequest request) async {
    final response = await _client.post(
      ApiConfig.meetings,
      body: request.toJson(),
    );
    return MeetingModel.fromJson(response as Map<String, dynamic>);
  }

  /// Get all meetings for a user
  Future<List<MeetingSummaryModel>> getMeetingsByUserId(int userId) async {
    final response = await _client.get(
      ApiConfig.meetings,
      queryParams: {'userId': userId},
    );
    return (response as List<dynamic>)
        .map((e) => MeetingSummaryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Get meeting by ID with full details
  Future<MeetingModel> getMeetingById(int id) async {
    final response = await _client.get(ApiConfig.meetingById(id));
    return MeetingModel.fromJson(response as Map<String, dynamic>);
  }

  /// Record an attention check-in
  Future<MeetingModel> checkIn(int meetingId, CheckInRequest request) async {
    final response = await _client.post(
      ApiConfig.meetingCheckins(meetingId),
      body: request.toJson(),
    );
    return MeetingModel.fromJson(response as Map<String, dynamic>);
  }

  /// End a meeting and generate insights
  Future<MeetingModel> endMeeting(int id) async {
    final response = await _client.post(ApiConfig.meetingEnd(id));
    return MeetingModel.fromJson(response as Map<String, dynamic>);
  }

  /// Manually trigger a check-in prompt (for testing)
  Future<void> triggerCheckInPrompt(int id) async {
    await _client.post(ApiConfig.meetingCheckinPrompt(id));
  }
}
