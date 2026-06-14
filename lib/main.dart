import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'navigation/main_nav.dart';

void main() {
  runApp(const MeetingMosaicApp());
}

/// Root widget for the Meeting Mosaic app.
class MeetingMosaicApp extends StatelessWidget {
  const MeetingMosaicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meeting Mosaic',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainNav(),
    );
  }
}
