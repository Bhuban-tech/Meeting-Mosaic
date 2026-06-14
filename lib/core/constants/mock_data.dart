import '../../models/meeting.dart';

/// Static mock data so the UI can be previewed without a backend.
/// Replace with real repository/API calls when wiring up data.
class MockData {
  MockData._();

  static final List<Meeting> recentMeetings = [
    Meeting(
      id: '1',
      title: 'Product Sync',
      date: DateTime.now(),
      attentionScore: 84,
      samples: _sampleSeries(seed: 1),
      insights: const [
        MeetingInsight(
          icon: '🔔',
          title: 'Most distracted at 2:30 PM',
          subtitle: '"Thinking about pizza"',
        ),
        MeetingInsight(
          icon: '🎯',
          title: 'Peak focus during demo',
          subtitle: '11 min stretch at 91% attention',
        ),
      ],
    ),
    Meeting(
      id: '2',
      title: 'Design Review',
      date: DateTime.now().subtract(const Duration(days: 1)),
      attentionScore: 62,
      samples: _sampleSeries(seed: 2),
    ),
    Meeting(
      id: '3',
      title: 'Q3 Planning',
      date: DateTime.now().subtract(const Duration(days: 3)),
      attentionScore: 91,
      samples: _sampleSeries(seed: 3),
    ),
    Meeting(
      id: '4',
      title: 'All-Hands',
      date: DateTime.now().subtract(const Duration(days: 4)),
      attentionScore: 38,
      samples: _sampleSeries(seed: 4),
    ),
  ];

  static List<AttentionSample> _sampleSeries({required int seed}) {
    final levels = [
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.distracted,
      AttentionLevel.focused,
      AttentionLevel.lost,
      AttentionLevel.focused,
      AttentionLevel.distracted,
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.distracted,
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.lost,
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.focused,
      AttentionLevel.distracted,
      AttentionLevel.focused,
      AttentionLevel.focused,
    ];

    final values = <double>[
      0.7, 0.85, 0.4, 0.9, 0.25, 0.8, 0.45, 0.75, 0.95, 0.9,
      0.5, 0.85, 0.92, 0.3, 0.88, 0.95, 0.8, 0.55, 0.9, 0.97,
    ];

    final start = DateTime.now().subtract(const Duration(minutes: 42));
    return List.generate(levels.length, (i) {
      return AttentionSample(
        time: start.add(Duration(minutes: (42 / levels.length * i).round())),
        level: levels[(i + seed) % levels.length],
        value: values[(i + seed) % values.length],
      );
    });
  }
}
