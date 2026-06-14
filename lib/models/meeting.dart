/// Represents a single meeting summary shown on the home screen
/// and used as the basis for the results/heatmap screen.
class Meeting {
  final String id;
  final String title;
  final DateTime date;

  /// Overall attention score, 0-100.
  final double attentionScore;

  /// Optional minute-by-minute attention samples used to render
  /// the focus-over-time chart on the results screen.
  final List<AttentionSample>? samples;

  /// Optional human-readable insights, e.g. distraction notes.
  final List<MeetingInsight>? insights;

  const Meeting({
    required this.id,
    required this.title,
    required this.date,
    required this.attentionScore,
    this.samples,
    this.insights,
  });
}

/// A single attention reading captured during a meeting.
enum AttentionLevel { focused, distracted, lost }

class AttentionSample {
  final DateTime time;
  final AttentionLevel level;

  /// Bar height value (0-1) used purely for chart visuals.
  final double value;

  const AttentionSample({
    required this.time,
    required this.level,
    required this.value,
  });
}

/// A textual insight surfaced on the results screen, e.g.
/// "Most distracted at 2:30 PM - Thinking about pizza".
class MeetingInsight {
  final String icon; // emoji or icon key
  final String title;
  final String? subtitle;

  const MeetingInsight({
    required this.icon,
    required this.title,
    this.subtitle,
  });
}
