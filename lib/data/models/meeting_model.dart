/// Meeting status enum matching backend MeetingStatus
enum MeetingStatusApi {
  scheduled,
  active,
  ended;

  static MeetingStatusApi fromString(String value) {
    switch (value.toUpperCase()) {
      case 'SCHEDULED':
        return MeetingStatusApi.scheduled;
      case 'ACTIVE':
        return MeetingStatusApi.active;
      case 'ENDED':
        return MeetingStatusApi.ended;
      default:
        return MeetingStatusApi.scheduled;
    }
  }

  String toJson() => name.toUpperCase();
}

/// Attention level enum matching backend AttentionLevel
enum AttentionLevelApi {
  veryLow,
  low,
  medium,
  high,
  veryHigh;

  static AttentionLevelApi fromString(String value) {
    switch (value.toUpperCase()) {
      case 'VERY_LOW':
        return AttentionLevelApi.veryLow;
      case 'LOW':
        return AttentionLevelApi.low;
      case 'MEDIUM':
        return AttentionLevelApi.medium;
      case 'HIGH':
        return AttentionLevelApi.high;
      case 'VERY_HIGH':
        return AttentionLevelApi.veryHigh;
      default:
        return AttentionLevelApi.medium;
    }
  }

  String toJson() {
    switch (this) {
      case AttentionLevelApi.veryLow:
        return 'VERY_LOW';
      case AttentionLevelApi.low:
        return 'LOW';
      case AttentionLevelApi.medium:
        return 'MEDIUM';
      case AttentionLevelApi.high:
        return 'HIGH';
      case AttentionLevelApi.veryHigh:
        return 'VERY_HIGH';
    }
  }
}

/// Attention sample model matching backend AttentionSample
class AttentionSampleModel {
  final int id;
  final AttentionLevelApi level;
  final String? note;
  final DateTime recordedAt;

  const AttentionSampleModel({
    required this.id,
    required this.level,
    this.note,
    required this.recordedAt,
  });

  factory AttentionSampleModel.fromJson(Map<String, dynamic> json) {
    return AttentionSampleModel(
      id: json['id'] as int,
      level: AttentionLevelApi.fromString(json['level'] as String),
      note: json['note'] as String?,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}

/// Meeting insight model matching backend MeetingInsight
class MeetingInsightModel {
  final int id;
  final String title;
  final String description;
  final String type;

  const MeetingInsightModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
  });

  factory MeetingInsightModel.fromJson(Map<String, dynamic> json) {
    return MeetingInsightModel(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
    );
  }
}

/// Full meeting model matching backend MeetingResponse
class MeetingModel {
  final int id;
  final String title;
  final MeetingStatusApi status;
  final DateTime startTime;
  final DateTime? endTime;
  final double? avgAttention;
  final List<AttentionSampleModel> samples;
  final List<MeetingInsightModel> insights;

  const MeetingModel({
    required this.id,
    required this.title,
    required this.status,
    required this.startTime,
    this.endTime,
    this.avgAttention,
    this.samples = const [],
    this.insights = const [],
  });

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    return MeetingModel(
      id: json['id'] as int,
      title: json['title'] as String,
      status: MeetingStatusApi.fromString(json['status'] as String),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      avgAttention: json['avgAttention'] != null
          ? (json['avgAttention'] as num).toDouble()
          : null,
      samples: (json['samples'] as List<dynamic>?)
              ?.map((e) => AttentionSampleModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      insights: (json['insights'] as List<dynamic>?)
              ?.map((e) => MeetingInsightModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

/// Meeting summary model matching backend MeetingSummaryResponse
class MeetingSummaryModel {
  final int id;
  final String title;
  final MeetingStatusApi status;
  final DateTime startTime;
  final DateTime? endTime;
  final double? avgAttention;

  const MeetingSummaryModel({
    required this.id,
    required this.title,
    required this.status,
    required this.startTime,
    this.endTime,
    this.avgAttention,
  });

  factory MeetingSummaryModel.fromJson(Map<String, dynamic> json) {
    return MeetingSummaryModel(
      id: json['id'] as int,
      title: json['title'] as String,
      status: MeetingStatusApi.fromString(json['status'] as String),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      avgAttention: json['avgAttention'] != null
          ? (json['avgAttention'] as num).toDouble()
          : null,
    );
  }
}

/// Request to create a new meeting
class CreateMeetingRequest {
  final String title;
  final int userId;

  const CreateMeetingRequest({
    required this.title,
    required this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'userId': userId,
    };
  }
}

/// Request to record a check-in
class CheckInRequest {
  final AttentionLevelApi level;
  final String? note;

  const CheckInRequest({
    required this.level,
    this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'level': level.toJson(),
      if (note != null) 'note': note,
    };
  }
}

/// WebSocket check-in prompt notification
class CheckInPromptNotification {
  final int meetingId;
  final DateTime promptTime;
  final String message;

  const CheckInPromptNotification({
    required this.meetingId,
    required this.promptTime,
    required this.message,
  });

  factory CheckInPromptNotification.fromJson(Map<String, dynamic> json) {
    return CheckInPromptNotification(
      meetingId: json['meetingId'] as int,
      promptTime: DateTime.parse(json['promptTime'] as String),
      message: json['message'] as String,
    );
  }
}
