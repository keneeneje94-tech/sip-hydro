import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'services/app_state.dart';
import 'services/storage_service.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/home/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final storage = await StorageService.init();
  final appState = AppState(storage);
  
  final notificationService = NotificationService();
  await notificationService.init();
  notificationService.onActionReceived = (actionId) {
    appState.handleNotificationAction(actionId);
  };

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const SipHydroApp(),
    ),
  );
}

class SipHydroApp extends StatelessWidget {
  const SipHydroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SipHydro',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: Consumer<AppState>(
        builder: (context, state, child) {
          if (state.isLoading) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (state.isFirstLaunch) {
            return const OnboardingScreen();
          }
          return const HomeScreen();
        },
      ),
    );
  }
}
