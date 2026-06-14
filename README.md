# Meeting Mosaic — Flutter UI

A Flutter implementation of the "Meeting Mosaic" meeting-attention-tracker
UI: home dashboard, live meeting session, attention check-in dialog, and
meeting recap/heatmap screen.

## Getting started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.x (Dart >= 3.0).

## Folder structure

```
lib/
├── main.dart                     # App entry point
├── core/
│   ├── theme/
│   │   ├── app_colors.dart       # Color palette (focus/distracted/lost, gradients)
│   │   └── app_theme.dart        # ThemeData, spacing & radius constants
│   └── constants/
│       └── mock_data.dart        # Sample meetings/attention data for previews
├── models/
│   └── meeting.dart               # Meeting, AttentionSample, MeetingInsight models
├── navigation/
│   └── main_nav.dart              # Bottom nav shell (Home / History / Profile)
├── screens/
│   ├── home/
│   │   └── home_screen.dart       # Dashboard: greeting, CTA, stats, recent meetings
│   ├── active_meeting/
│   │   └── active_meeting_screen.dart  # Live session: timer, pulse circle, wave bg
│   ├── attention_checkin/
│   │   └── attention_checkin_dialog.dart # Blurred overlay check-in dialog
│   ├── results/
│   │   └── results_screen.dart    # Meeting recap: score, focus chart, insights
│   ├── history/
│   │   └── history_screen.dart    # Full meeting history list
│   └── profile/
│       └── profile_screen.dart    # User profile & settings
└── widgets/
    ├── gradient_button.dart       # GradientButton & SolidButton (CTAs)
    ├── meeting_card.dart          # Recent meeting list item with progress bar
    ├── stat_card.dart             # Small stat tile (avg focus / meetings / hours)
    ├── pulse_circle.dart          # Animated "Listening..." pulse circle
    ├── wave_background.dart       # Subtle animated wave background
    └── attention_chart.dart       # fl_chart bar chart + legend
```

## Color palette

| Token        | Hex       | Usage                          |
|---------------|-----------|--------------------------------|
| Focused       | `#2ECC71` | High attention, primary actions |
| Distracted    | `#F1C40F` | Medium attention                |
| Lost          | `#E74C3C` | Low attention, destructive actions |
| Background    | `#F8F9FA` | Screen background               |
| Text primary  | `#2C3E50` | Headings, body text             |

Gradients run from `#2ECC71` (green) to `#3498DB` (blue), used on primary
buttons, the live-session header chip, and the recap score card.

## Notes

- Fonts use `google_fonts` (Poppins for headings, Inter for body).
- Charts use `fl_chart` for the focus-over-time bar chart.
- All data is mocked in `core/constants/mock_data.dart` — swap in a real
  repository/API layer when wiring up the backend.
- Corner radius is standardized at 24px (`AppRadii.card`) to match the
  rounded, glassmorphism-inspired design.
