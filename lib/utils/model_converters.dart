import '../data/models/meeting_model.dart';
import '../models/meeting.dart';

/// Utility class to convert between API models and UI models
class ModelConverters {
  ModelConverters._();

  /// Convert API AttentionLevelApi to UI AttentionLevel
  static AttentionLevel toUiAttentionLevel(AttentionLevelApi level) {
    switch (level) {
      case AttentionLevelApi.veryHigh:
      case AttentionLevelApi.high:
        return AttentionLevel.focused;
      case AttentionLevelApi.medium:
      case AttentionLevelApi.low:
        return AttentionLevel.distracted;
      case AttentionLevelApi.veryLow:
        return AttentionLevel.lost;
    }
  }

  /// Convert UI AttentionLevel to API AttentionLevelApi
  static AttentionLevelApi toApiAttentionLevel(AttentionLevel level) {
    switch (level) {
      case AttentionLevel.focused:
        return AttentionLevelApi.high;
      case AttentionLevel.distracted:
        return AttentionLevelApi.medium;
      case AttentionLevel.lost:
        return AttentionLevelApi.veryLow;
    }
  }

  /// Convert API MeetingModel to UI Meeting
  static Meeting toUiMeeting(MeetingModel model) {
    return Meeting(
      id: model.id.toString(),
      title: model.title,
      date: model.startTime,
      attentionScore: model.avgAttention ?? 0,
      samples: model.samples.map((s) => toUiAttentionSample(s)).toList(),
      insights: model.insights.map((i) => toUiMeetingInsight(i)).toList(),
    );
  }

  /// Convert API MeetingSummaryModel to UI Meeting
  static Meeting toUiMeetingFromSummary(MeetingSummaryModel model) {
    return Meeting(
      id: model.id.toString(),
      title: model.title,
      date: model.startTime,
      attentionScore: model.avgAttention ?? 0,
    );
  }

  /// Convert API AttentionSampleModel to UI AttentionSample
  static AttentionSample toUiAttentionSample(AttentionSampleModel model) {
    final level = toUiAttentionLevel(model.level);
    return AttentionSample(
      time: model.recordedAt,
      level: level,
      value: _levelToValue(model.level),
    );
  }

  /// Convert API MeetingInsightModel to UI MeetingInsight
  static MeetingInsight toUiMeetingInsight(MeetingInsightModel model) {
    return MeetingInsight(
      icon: _typeToIcon(model.type),
      title: model.title,
      subtitle: model.description,
    );
  }

  /// Convert attention level to chart value (0-1)
  static double _levelToValue(AttentionLevelApi level) {
    switch (level) {
      case AttentionLevelApi.veryHigh:
        return 0.95;
      case AttentionLevelApi.high:
        return 0.8;
      case AttentionLevelApi.medium:
        return 0.6;
      case AttentionLevelApi.low:
        return 0.4;
      case AttentionLevelApi.veryLow:
        return 0.2;
    }
  }

  /// Convert insight type to emoji icon
  static String _typeToIcon(String type) {
    switch (type.toLowerCase()) {
      case 'distraction':
        return '🔔';
      case 'peak_focus':
        return '🎯';
      case 'improvement':
        return '📈';
      case 'warning':
        return '⚠️';
      default:
        return '💡';
    }
  }
}
