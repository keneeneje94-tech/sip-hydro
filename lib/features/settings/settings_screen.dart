import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../core/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Settings')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background,
              AppTheme.waterBlue.withOpacity(0.02),
              AppTheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            physics: const BouncingScrollPhysics(),
            children: [
              // --- GOAL SECTION ---
              _buildSection(context, 'Hydration', [
                _buildSettingsTile(
                  context,
                  'Daily Target',
                  '${state.userProfile?.dailyTargetMl ?? 0} ${state.userProfile?.preferredUnit ?? "ml"}',
                  Icons.track_changes_rounded,
                  onTap: () => _editTarget(context, state),
                ),
                _buildSettingsTile(
                  context,
                  'Preferred Units',
                  state.userProfile?.preferredUnit?.toUpperCase() ?? "ML",
                  Icons.straighten_rounded,
                  onTap: () => _editUnits(context, state),
                ),
              ]),

              const SizedBox(height: 24),

              // --- ACCOUNT SECTION ---
              _buildSection(context, 'Sync & Account', [
                if (state.currentUserId == null)
                  _buildSettingsTile(
                    context,
                    'Sign In',
                    'Backup data & join circles',
                    Icons.cloud_upload_outlined,
                    iconColor: AppTheme.waterBlue,
                    onTap: () => _showAuthOptions(context, state),
                  )
                else
                  _buildSettingsTile(
                    context,
                    'Linked Account',
                    state.currentUserId!,
                    Icons.account_circle_outlined,
                    trailing: TextButton(
                      onPressed: () => state.signOut(),
                      child: const Text('SIGN OUT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ]),

              const SizedBox(height: 24),

              // --- REMINDERS SECTION ---
              _buildSection(context, 'Reminders', [
                _buildSwitchTile(
                   context,
                  'Enable Notifications',
                  state.reminderSettings?.enabled ?? false,
                  Icons.notifications_active_outlined,
                  (val) {
                    if (state.reminderSettings != null) {
                      state.reminderSettings = state.reminderSettings!.copyWith(enabled: val);
                      state.generateAndScheduleReminders();
                    }
                  },
                ),
                _buildSettingsTile(
                  context,
                  'Wake Time',
                  state.reminderSettings?.wakeTime ?? '',
                  Icons.wb_sunny_outlined,
                  onTap: () => _editTime(context, state, isWake: true),
                ),
                _buildSettingsTile(
                  context,
                  'Sleep Time',
                  state.reminderSettings?.sleepTime ?? '',
                  Icons.nightlight_outlined,
                  onTap: () => _editTime(context, state, isWake: false),
                ),
              ]),

              const SizedBox(height: 48),

              // --- DANGER ZONE ---
              Column(
                children: [
                   TextButton(
                    onPressed: () => _showResetConfirmation(context, state),
                    child: Text('Reset Local Data', style: TextStyle(color: AppTheme.secondaryText.withOpacity(0.5), fontSize: 13)),
                  ),
                  if (state.currentUserId != null)
                    TextButton(
                      onPressed: () => _showDeleteConfirmation(context, state),
                      child: const Text('Delete Account', style: TextStyle(color: AppTheme.alert, fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: AppTheme.secondaryText.withOpacity(0.6),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(BuildContext context, String title, String subtitle, IconData icon, {VoidCallback? onTap, Color? iconColor, Widget? trailing}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppTheme.secondaryText).withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppTheme.secondaryText.withOpacity(0.7), size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    );
  }

  Widget _buildSwitchTile(BuildContext context, String title, bool value, IconData icon, Function(bool) onChanged) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.waterBlue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.notifications_active_outlined, color: AppTheme.waterBlue, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onChanged,
    );
  }

  void _editTarget(BuildContext context, AppState state) {
    int current = state.userProfile?.dailyTargetMl ?? 2500;
    showDialog(
      context: context,
      builder: (c) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: const Text('Edit Daily Target'),
          content: TextField(
            keyboardType: TextInputType.number,
            autofocus: true,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            onChanged: (v) => current = int.tryParse(v) ?? current,
            decoration: InputDecoration(
              suffixText: state.userProfile?.preferredUnit ?? "ml",
              hintText: 'e.g., 3000',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (state.userProfile != null) {
                  state.saveProfile(state.userProfile!.copyWith(
                    dailyTargetMl: current,
                    manualTargetOverride: true,
                  ));
                }
                Navigator.pop(c);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _editUnits(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Select Units'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildUnitOption(context, state, 'Milliliters (ml)', 'ml'),
            _buildUnitOption(context, state, 'Ounces (oz)', 'oz'),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitOption(BuildContext context, AppState state, String label, String unit) {
    return ListTile(
      title: Text(label),
      onTap: () {
        if (state.userProfile != null) {
          state.saveProfile(state.userProfile!.copyWith(preferredUnit: unit));
        }
        Navigator.pop(context);
      },
    );
  }

  Future<void> _editTime(BuildContext context, AppState state, {required bool isWake}) async {
    final currentStr = isWake ? state.reminderSettings?.wakeTime : state.reminderSettings?.sleepTime;
    TimeOfDay initialTime = const TimeOfDay(hour: 7, minute: 0);
    
    if (currentStr != null && currentStr.contains(':')) {
      final parts = currentStr.split(':');
      initialTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }

    final val = await showTimePicker(context: context, initialTime: initialTime);
    
    if (val != null && state.reminderSettings != null) {
      final newTimeStr = '${val.hour}:${val.minute}';
      if (isWake) {
        state.reminderSettings = state.reminderSettings!.copyWith(wakeTime: newTimeStr);
      } else {
        state.reminderSettings = state.reminderSettings!.copyWith(sleepTime: newTimeStr);
      }
      state.generateAndScheduleReminders();
    }
  }

  void _showAuthOptions(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (c) => Container(
        padding: const EdgeInsets.all(32.0),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text('Sync SipHydro', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 8),
            Text('Connect to backup your flow and join friends.', style: TextStyle(color: AppTheme.secondaryText.withOpacity(0.6)), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                state.signIn('apple');
                Navigator.pop(c);
              },
              icon: const Icon(Icons.apple),
              label: const Text('Continue with Apple'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                state.signIn('google');
                Navigator.pop(c);
              },
              icon: const Icon(Icons.g_mobiledata, size: 30),
              label: const Text('Continue with Google'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetConfirmation(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset local data?'),
        content: const Text('This will clear your recent logs and settings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await state.resetLocalData();
              Navigator.pop(c);
            },
            child: const Text('Reset Data', style: TextStyle(color: AppTheme.alert)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text('This will permanently delete your cloud profile. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await state.deleteAccount();
              Navigator.pop(c);
            },
            child: const Text('Delete Permanently', style: TextStyle(color: AppTheme.alert, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
