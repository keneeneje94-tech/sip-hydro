import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../services/haptic_service.dart';
import '../../services/notification_service.dart';
import '../../models/user_profile.dart';
import '../../models/reminder_settings.dart';
import '../../core/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  
  String _preferredUnit = 'ml';
  String _ageRange = '25-34';
  String _sex = 'other';
  double _weight = 70.0;
  String _activityLevel = 'moderate';
  String _climatePreference = 'normal';
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 0);
  int _suggestedTargetMl = 2500;
  bool _remindersEnabled = true;

  void _nextPage() {
    FocusScope.of(context).unfocus();
    HapticService.lightTap();
    _pageController.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutQuart,
    );
  }

  void _calculateTarget() {
    final state = context.read<AppState>();
    setState(() {
      _suggestedTargetMl = state.calculateSuggestedTarget(_weight, _activityLevel, _climatePreference);
    });
    _nextPage();
  }

  void _finishOnboarding() async {
    final state = context.read<AppState>();
    HapticService.success();
    
    final profile = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      ageRange: _ageRange,
      sex: _sex,
      weight: _weight,
      activityLevel: _activityLevel,
      climatePreference: _climatePreference,
      wakeTime: '${_wakeTime.hour}:${_wakeTime.minute}',
      sleepTime: '${_sleepTime.hour}:${_sleepTime.minute}',
      preferredUnit: _preferredUnit,
      dailyTargetMl: _suggestedTargetMl,
      manualTargetOverride: false,
    );

    final settings = ReminderSettings(
      enabled: _remindersEnabled,
      wakeTime: '${_wakeTime.hour}:${_wakeTime.minute}',
      sleepTime: '${_sleepTime.hour}:${_sleepTime.minute}',
      reminderStyle: 'gentle',
      snoozeMinutesOptions: [15, 30, 60],
      generatedReminderTimes: [],
    );

    await state.saveProfile(profile);
    state.reminderSettings = settings;
    
    if (_remindersEnabled) {
      final notif = NotificationService();
      await notif.requestPermissions();
      await state.generateAndScheduleReminders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          // Subtle background elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppTheme.waterBlue.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildProgressBar(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildWelcomePage(),
                      _buildUnitsPage(),
                      _buildBasicInfoPage(),
                      _buildLifestylePage(),
                      _buildSchedulePage(),
                      _buildTargetPage(),
                      _buildRemindersPage(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Row(
        children: List.generate(7, (index) {
          final isCompleted = _pageController.hasClients && (_pageController.page ?? 0).round() >= index;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.waterBlue : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.waterBlue.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.waves_rounded, size: 80, color: AppTheme.waterBlue),
          ),
          const SizedBox(height: 48),
          Text(
            'Welcome to\nSipHydro',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(height: 1.1),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'A calm, intelligent companion for your hydration journey.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.secondaryText.withOpacity(0.6)),
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _nextPage,
            child: const Text('Begin Habit'),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitsPage() {
    return _buildOnboardingPage(
      title: 'How do you measure?',
      subtitle: 'Choose your preferred volume unit for logging.',
      content: Column(
        children: [
          _buildSelectionCard(
            title: 'Milliliters',
            subtitle: 'ml',
            isSelected: _preferredUnit == 'ml',
            onTap: () => setState(() => _preferredUnit = 'ml'),
          ),
          const SizedBox(height: 16),
          _buildSelectionCard(
            title: 'Ounces',
            subtitle: 'oz',
            isSelected: _preferredUnit == 'oz',
            onTap: () => setState(() => _preferredUnit = 'oz'),
          ),
        ],
      ),
      onNext: _nextPage,
    );
  }

  Widget _buildBasicInfoPage() {
    return _buildOnboardingPage(
      title: 'A bit about you',
      subtitle: 'To calculate your unique hydration needs.',
      content: Column(
        children: [
          _buildInsetGroup([
            _buildDropdownTile(
              label: 'Age Range',
              value: _ageRange,
              items: ['Under 18', '18-24', '25-34', '35-44', '45-54', '55+'],
              onChanged: (val) => setState(() => _ageRange = val!),
            ),
            _buildDropdownTile(
              label: 'Biological Sex',
              value: _sex,
              items: ['male', 'female', 'other'],
              onChanged: (val) => setState(() => _sex = val!),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextFormField(
                initialValue: _weight.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Weight (${_preferredUnit == 'ml' ? 'kg' : 'lbs'})',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                ),
                onChanged: (v) => _weight = double.tryParse(v) ?? _weight,
              ),
            ),
          ]),
        ],
      ),
      onNext: _nextPage,
    );
  }

  Widget _buildLifestylePage() {
    return _buildOnboardingPage(
      title: 'Your daily flow',
      subtitle: 'How active are you on a regular day?',
      content: Column(
        children: [
          _buildSelectionCard(title: 'Low Activity', subtitle: 'Sedentary', isSelected: _activityLevel == 'low', onTap: () => setState(() => _activityLevel = 'low')),
          const SizedBox(height: 12),
          _buildSelectionCard(title: 'Moderate', subtitle: 'Daily movement', isSelected: _activityLevel == 'moderate', onTap: () => setState(() => _activityLevel = 'moderate')),
          const SizedBox(height: 12),
          _buildSelectionCard(title: 'Highly Active', subtitle: 'Regular intense exercise', isSelected: _activityLevel == 'high', onTap: () => setState(() => _activityLevel = 'high')),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 12),
            child: Text('CLIMATE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.5, color: Colors.grey)),
          ),
          Row(
            children: [
              Expanded(child: _buildSelectionCard(title: 'Normal', isSelected: _climatePreference == 'normal', onTap: () => setState(() => _climatePreference = 'normal'))),
              const SizedBox(width: 12),
              Expanded(child: _buildSelectionCard(title: 'Hot', isSelected: _climatePreference == 'hot', onTap: () => setState(() => _climatePreference = 'hot'))),
            ],
          ),
        ],
      ),
      onNext: _nextPage,
    );
  }

  Widget _buildSchedulePage() {
    return _buildOnboardingPage(
      title: 'Daily routine',
      subtitle: 'When do you usually wake and sleep?',
      content: _buildInsetGroup([
        _buildTimeTile('Wake Time', _wakeTime, (t) => setState(() => _wakeTime = t)),
        _buildTimeTile('Sleep Time', _sleepTime, (t) => setState(() => _sleepTime = t)),
      ]),
      onNext: _calculateTarget,
    );
  }

  Widget _buildTargetPage() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text('Suggested Goal', style: Theme.of(context).textTheme.headlineMedium),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.waterBlue, AppTheme.waterBlue.withOpacity(0.8)],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(color: AppTheme.waterBlue.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('$_suggestedTargetMl', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -2)),
                    const SizedBox(width: 8),
                    Text(_preferredUnit, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.6))),
                  ],
                ),
                const SizedBox(height: 8),
                Text('DAILY TARGET', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800, color: Colors.white.withOpacity(0.8), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'Tailored to your metabolism and climate.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.secondaryText.withOpacity(0.6)),
          ),
          TextButton(
            onPressed: _showManualAdjustDialog,
            child: const Text('Adjust Manually'),
          ),
          const Spacer(),
          ElevatedButton(onPressed: _nextPage, child: const Text('Accept Goal')),
        ],
      ),
    );
  }

  Widget _buildRemindersPage() {
    return _buildOnboardingPage(
      title: 'Flow Nudges',
      subtitle: 'Gentle, smart reminders to keep you on track.',
      content: _buildInsetGroup([
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.waterBlue),
          title: const Text('Enable Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
          value: _remindersEnabled,
          onChanged: (v) => setState(() => _remindersEnabled = v),
        ),
      ]),
      onNext: _finishOnboarding,
      nextLabel: 'Finish Setup',
    );
  }

  // --- Helpers ---

  Widget _buildOnboardingPage({required String title, required String subtitle, required Widget content, required VoidCallback onNext, String nextLabel = 'Next'}) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: AppTheme.secondaryText.withOpacity(0.6), height: 1.4)),
          const SizedBox(height: 40),
          Expanded(child: SingleChildScrollView(child: content)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: onNext, child: Text(nextLabel)),
        ],
      ),
    );
  }

  Widget _buildSelectionCard({required String title, String? subtitle, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.waterBlue.withOpacity(0.05) : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.waterBlue : AppTheme.waterBlue.withOpacity(0.05), width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: isSelected ? AppTheme.waterBlue : AppTheme.secondaryText)),
                  if (subtitle != null) Text(subtitle, style: TextStyle(fontSize: 12, color: isSelected ? AppTheme.waterBlue.withOpacity(0.6) : AppTheme.secondaryText.withOpacity(0.4))),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.waterBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildInsetGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDropdownTile({required String label, required String value, required List<String> items, required Function(String?) onChanged}) {
    return ListTile(
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTimeTile(String label, TimeOfDay time, Function(TimeOfDay) onChange) {
    return ListTile(
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Text(time.format(context), style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.waterBlue)),
      onTap: () async {
        final val = await showTimePicker(context: context, initialTime: time);
        if (val != null) onChange(val);
      },
    );
  }

  void _showManualAdjustDialog() {
    int current = _suggestedTargetMl;
    showDialog(
      context: context,
      builder: (c) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: const Text('Daily Target'),
          content: TextField(
            autofocus: true,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            onChanged: (v) => current = int.tryParse(v) ?? _suggestedTargetMl,
            decoration: InputDecoration(suffixText: _preferredUnit),
          ),
          actions: [
             TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
             ElevatedButton(onPressed: () { setState(() => _suggestedTargetMl = current); Navigator.pop(c); }, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
