import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'navigation/main_nav.dart';
import 'providers/providers.dart';
import 'screens/onboarding/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize service locator
  sl.init();
  
  runApp(const MeetingMosaicApp());
}

/// Root widget for the Meeting Mosaic app.
class MeetingMosaicApp extends StatelessWidget {
  const MeetingMosaicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: sl.userProvider),
        ChangeNotifierProvider.value(value: sl.meetingProvider),
      ],
      child: MaterialApp(
        title: 'Meeting Mosaic',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AppStartup(),
      ),
    );
  }
}

/// Handles app startup - checks if user exists
class AppStartup extends StatefulWidget {
  const AppStartup({super.key});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final userProvider = context.read<UserProvider>();
    await userProvider.initialize();
    
    if (!mounted) return;
    
    // Navigate based on user state
    if (userProvider.isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNav()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
