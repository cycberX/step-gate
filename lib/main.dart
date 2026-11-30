import 'package:flutter/material.dart';
import 'models/step_gate_models.dart';
import 'screens/apps_gate_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/floating_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StepGateApp());
}

class StepGateApp extends StatelessWidget {
  const StepGateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StepGate',
      debugShowCheckedModeBanner: false,
      theme: buildStepGateTheme(),
      home: const SplashScreen(
        nextScreen: StepGateMainScaffold(),
      ),
    );
  }
}

class StepGateMainScaffold extends StatefulWidget {
  const StepGateMainScaffold({super.key});

  @override
  State<StepGateMainScaffold> createState() => _StepGateMainScaffoldState();
}

class _StepGateMainScaffoldState extends State<StepGateMainScaffold> {
  int _currentIndex = 0;

  int _steps = 8450;
  int _stepGoal = 10000;
  int _waterGlasses = 7;
  int _weightKg = 70;
  int _selectedDayIndex = 1;

  final List<GatedApp> _apps = [
    GatedApp(
      name: 'Instagram',
      packageName: 'com.instagram.android',
      requiredSteps: 6000,
    ),
    GatedApp(
      name: 'YouTube',
      packageName: 'com.google.android.youtube',
      requiredSteps: 8000,
    ),
    GatedApp(
      name: 'X / Twitter',
      packageName: 'com.twitter.android',
      requiredSteps: 10000,
    ),
    GatedApp(
      name: 'Reddit',
      packageName: 'com.reddit.frontpage',
      requiredSteps: 12000,
    ),
  ];

  void _addSteps(int delta) {
    setState(() {
      _steps = (_steps + delta).clamp(0, 100000);
    });
  }

  @override
  Widget build(BuildContext context) {
    final calories = (_steps * 0.045).round();
    final distanceKm = _steps * 0.00078;
    final activeMinutes = (_steps / 110).round();

    final screens = [
      HomeDashboardScreen(
        steps: _steps,
        stepGoal: _stepGoal,
        calories: calories,
        distanceKm: distanceKm,
        waterGlasses: _waterGlasses,
        activeMinutes: activeMinutes,
        weightKg: _weightKg,
        selectedDayIndex: _selectedDayIndex,
        apps: _apps,
        onSelectDay: (i) => setState(() => _selectedDayIndex = i),
        onAddSteps: _addSteps,
        onAddWater: () => setState(() => _waterGlasses++),
        onJumpToApps: () => setState(() => _currentIndex = 2),
      ),
      CalendarScreen(
        todaySteps: _steps,
        stepGoal: _stepGoal,
        selectedDayIndex: _selectedDayIndex,
        onSelectDay: (i) => setState(() => _selectedDayIndex = i),
      ),
      AppsGateScreen(
        currentSteps: _steps,
        apps: _apps,
        onToggleApp: (idx, enabled) =>
            setState(() => _apps[idx].isGateEnabled = enabled),
        onSimulateWalk: () => _addSteps(2000),
      ),
      SettingsScreen(
        stepGoal: _stepGoal,
        weightKg: _weightKg,
        waterGlasses: _waterGlasses,
        onStepGoalChanged: (v) => setState(() => _stepGoal = v),
        onWeightChanged: (v) => setState(() => _weightKg = v),
        onWaterChanged: (v) => setState(() => _waterGlasses = v),
      ),
    ];

    return Scaffold(
      backgroundColor: StepGateColors.pureWhite,
      extendBody: true,
      body: screens[_currentIndex],
      bottomNavigationBar: Zee5FloatingNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}