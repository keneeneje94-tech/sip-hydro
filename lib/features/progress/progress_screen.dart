import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../core/theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    int avgIntake = state.allProgress.isEmpty 
        ? 0 
        : (state.allProgress.fold(0, (sum, p) => sum + p.consumedMl) / state.allProgress.length).round();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Insights')),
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- KEY STATS ---
                  Row(
                    children: [
                      Expanded(child: _buildPremiumStatCard(context, 'Average', '$avgIntake', 'ml', Icons.analytics_rounded)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildPremiumStatCard(context, 'Record', '${state.bestStreak}d', 'streak', Icons.auto_awesome_rounded)),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // --- 7-DAY CHART ---
                  Text('Weekly Snapshot', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildPremiumWeeklyChart(context, state),
                  const SizedBox(height: 32),

                  // --- 30-DAY CONSISTENCY ---
                  Text('30-Day Flow', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildFlowHeatmap(context, state),
                  const SizedBox(height: 32),

                  // --- HISTORY LIST ---
                  Text('History', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  if (state.allProgress.isEmpty)
                    _buildEmptyHistory(context)
                  else
                    ...state.allProgress.reversed.take(10).map((p) => _buildHistoryItem(context, p)).toList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumStatCard(BuildContext context, String label, String value, String unit, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.waterBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.waterBlue, size: 20),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(width: 4),
              Text(unit, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 0.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPremiumWeeklyChart(BuildContext context, AppState state) {
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
    final progressMap = {for (var p in state.allProgress) DateTime(p.date.year, p.date.month, p.date.day): p};

    return Container(
      height: 180,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: last7Days.map((date) {
          final p = progressMap[date];
          final percent = p == null ? 0.0 : (p.consumedMl / p.targetMl).clamp(0.0, 1.2);
          final isToday = date.day == now.day && date.month == now.month && date.year == now.year;
          
          return Column(
            children: [
              Expanded(
                child: Container(
                  width: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.waterBlue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    height: (180 - 80) * (percent > 1.0 ? 1.0 : percent),
                    width: 16,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          AppTheme.waterBlue,
                          percent >= 1.0 ? AppTheme.waterAccent : AppTheme.waterBlue.withOpacity(0.6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        if (percent >= 1.0)
                          BoxShadow(color: AppTheme.waterBlue.withOpacity(0.3), blurRadius: 8, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                ['S', 'M', 'T', 'W', 'T', 'F', 'S'][date.weekday % 7],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                  color: isToday ? AppTheme.waterBlue : AppTheme.secondaryText.withOpacity(0.5),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFlowHeatmap(BuildContext context, AppState state) {
    final now = DateTime.now();
    final last35Days = List.generate(35, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 34 - i)));
    final progressMap = {for (var p in state.allProgress) DateTime(p.date.year, p.date.month, p.date.day): p};

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
      ),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: last35Days.map((date) {
          final p = progressMap[date];
          final percent = p == null ? 0.0 : (p.consumedMl / p.targetMl).clamp(0.0, 1.0);
          final opacity = 0.1 + (percent * 0.8);
          final isToday = date.day == now.day && date.month == now.month && date.year == now.year;

          return Container(
            decoration: BoxDecoration(
              color: p == null ? AppTheme.background : AppTheme.waterBlue.withOpacity(opacity),
              borderRadius: BorderRadius.circular(6),
              border: isToday ? Border.all(color: AppTheme.waterBlue, width: 2) : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, dynamic p) {
    final dateStr = '${p.date.month}/${p.date.day}';
    final percent = (p.consumedMl / p.targetMl * 100).round();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.completed ? AppTheme.successGreen.withOpacity(0.1) : AppTheme.waterBlue.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(
            p.completed ? Icons.check_circle_rounded : Icons.water_drop_rounded,
            color: p.completed ? AppTheme.successGreen : AppTheme.waterBlue.withOpacity(0.3),
            size: 20,
          ),
        ),
        title: Text(dateStr, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('$percent% of goal meta'),
        trailing: Text('${p.consumedMl} ml', style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.waterBlue)),
      ),
    );
  }

  Widget _buildEmptyHistory(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            Icon(Icons.waves_rounded, size: 48, color: AppTheme.waterBlue.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text('Start logging to see flow history.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
