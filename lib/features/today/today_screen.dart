import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../services/haptic_service.dart';
import '../../core/theme.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    
    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final target = state.userProfile?.dailyTargetMl ?? 2500;
    final now = DateTime.now();
    int consumed = state.waterLogs
        .where((log) => log.timestamp.year == now.year && log.timestamp.month == now.month && log.timestamp.day == now.day)
        .fold(0, (sum, log) => sum + log.amountMl);

    int left = target - consumed;
    if (left < 0) left = 0;

    double progressPercent = target > 0 ? (consumed / target) : 0;
    if (progressPercent > 1.0) progressPercent = 1.0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('SipHydro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.pushNamed(context, '/progress'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background,
              AppTheme.waterBlue.withOpacity(0.05),
              AppTheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- PREMIUM PROGRESS SECTION ---
                  ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: AppTheme.surface.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.waterBlue.withOpacity(0.15),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            AspectRatio(
                              aspectRatio: 1.2,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Progress Ring Glow
                                  Container(
                                    width: 240,
                                    height: 240,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.waterBlue.withOpacity(0.1),
                                          blurRadius: 40,
                                          spreadRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Advanced Wave Painter
                                  SizedBox.expand(
                                    child: AnimatedBuilder(
                                      animation: _controller,
                                      builder: (context, child) {
                                        return CustomPaint(
                                          painter: PremiumWavePainter(
                                            progress: progressPercent,
                                            animationValue: _controller.value,
                                            primaryColor: AppTheme.waterBlue,
                                            secondaryColor: AppTheme.waterAccent,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  // Inner Text
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$consumed',
                                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                          fontSize: 56,
                                          height: 1,
                                          color: AppTheme.primaryText.withOpacity(0.9),
                                        ),
                                      ),
                                      Text(
                                        'of $target ${state.userProfile?.preferredUnit ?? "ml"}',
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          color: AppTheme.secondaryText,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 2.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Stats Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildPremiumStat(context, 'TO GO', '$left ml', Icons.water_drop_outlined),
                                _buildVerticalDivider(),
                                _buildPremiumStat(context, 'NEXT', state.nextReminderTime, Icons.alarm_rounded),
                                _buildVerticalDivider(),
                                _buildPremiumStat(context, 'STREAK', '${state.currentStreak}D', Icons.local_fire_department_rounded),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- QUICK ACTIONS ---
                  Text('Log Intake', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildGlassAction(context, state, 250, 'Small')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildGlassAction(context, state, 500, 'Regular')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildGlassAction(context, state, 750, 'Large')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildCustomAction(context, state),
                  
                  const SizedBox(height: 32),

                  // --- SMARTER SUPPORT ---
                  if (state.weatherTargetAdjustment > 0 || state.habitPatternSuggestion != null) ...[
                    Text('Smarter Support', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    if (state.weatherTargetAdjustment > 0)
                      _buildInsightCard(
                        context, 
                        'High Temperature', 
                        'Increase goal by ${state.weatherTargetAdjustment}ml?',
                        Icons.thermostat_auto_rounded,
                        Colors.orange,
                        onAction: () => state.refreshAdaptiveSuggestions(),
                      ),
                    const SizedBox(height: 32),
                  ],

                  // --- ACCOUNTABILITY CIRCLE ---
                  if (state.circleMembers.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Friends', style: Theme.of(context).textTheme.titleLarge),
                        TextButton(
                          onPressed: () {}, 
                          child: const Text('Add Friends', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: AppTheme.waterBlue.withOpacity(0.05)),
                      ),
                      child: SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: state.circleMembers.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 24),
                          itemBuilder: (context, index) {
                            final member = state.circleMembers[index];
                            return Column(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 60,
                                      height: 60,
                                      child: CircularProgressIndicator(
                                        value: member.progressPercent,
                                        backgroundColor: AppTheme.waterBlue.withOpacity(0.05),
                                        color: AppTheme.waterBlue,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundColor: AppTheme.waterBlue.withOpacity(0.1),
                                      child: Text(
                                        member.name[0], 
                                        style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.waterBlue, fontSize: 18),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  member.name, 
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 11),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],

                  // --- RECENT LOGS ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/progress'),
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...state.waterLogs.reversed.take(3).map((log) => _buildActivityItem(context, state, log)).toList(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, AppState state, dynamic log) {
    final time = '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.waterBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.water_drop_rounded, color: AppTheme.waterBlue, size: 20),
        ),
        title: Text('${log.amountMl}ml', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(time, style: Theme.of(context).textTheme.bodySmall),
        trailing: IconButton(
          icon: Icon(Icons.delete_sweep_rounded, size: 20, color: Colors.grey.withOpacity(0.5)),
          onPressed: () => state.deleteWaterLog(log.id),
        ),
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 30, width: 1, color: Colors.grey.withOpacity(0.2));
  }

  Widget _buildPremiumStat(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: AppTheme.waterBlue.withOpacity(0.6)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  Widget _buildGlassAction(BuildContext context, AppState state, int amount, String label) {
    return InkWell(
      onTap: () {
        state.addWaterLog(amount, 'quick-add');
        HapticService.mediumTap();
        _showPremiumCelebration(context, amount);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.waterBlue.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: AppTheme.waterBlue.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text('+$amount', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.waterBlue)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAction(BuildContext context, AppState state) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.waterBlue, AppTheme.waterAccent],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.waterBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showCustomDialog(context, state),
          borderRadius: BorderRadius.circular(20),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: Colors.white),
                SizedBox(width: 8),
                Text('Custom Intake', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, String title, String subtitle, IconData icon, Color color, {VoidCallback? onAction}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          if (onAction != null)
            IconButton(
              onPressed: onAction,
              icon: const Icon(Icons.check_circle_rounded),
              color: color,
            ),
        ],
      ),
    );
  }

  void _showPremiumCelebration(BuildContext context, int amount) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: 100,
        left: 20,
        right: 20,
        child: FadeCelebration(amount: amount),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), () => entry.remove());
  }

  void _showCustomDialog(BuildContext context, AppState state) {
    int amount = 300;
    showDialog(
      context: context,
      builder: (c) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          title: const Text('Custom Intake'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  hintText: '300',
                  suffixText: 'ml',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (v) => amount = int.tryParse(v) ?? 0,
              ),
              const Text('How much did you drink?', style: TextStyle(color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 48)),
              onPressed: () {
                if (amount > 0) {
                  state.addWaterLog(amount, 'custom');
                  Navigator.pop(c);
                  HapticService.success();
                  _showPremiumCelebration(context, amount);
                }
              },
              child: const Text('Log'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- PREMIUM WAVE PAINTER (MULTI-LAYERED) ---
class PremiumWavePainter extends CustomPainter {
  final double progress;
  final double animationValue;
  final Color primaryColor;
  final Color secondaryColor;

  PremiumWavePainter({
    required this.progress,
    required this.animationValue,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Draw background circle with subtle inner glow
    final bgPaint = Paint()
      ..color = primaryColor.withOpacity(0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Clip to circle
    final clipPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.clipPath(clipPath);

    final yOffset = size.height * (1 - progress);

    // 1. Far Back Wave (Subtle)
    final farBackPaint = Paint()
      ..color = secondaryColor.withOpacity(0.15)
      ..style = PaintingStyle.fill;
    _drawWave(canvas, size, yOffset, animationValue * 0.8 + 0.3, farBackPaint, amplitude: 15, frequency: 1.2);

    // 2. Middle Wave
    final backPaint = Paint()
      ..color = secondaryColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    _drawWave(canvas, size, yOffset, animationValue + 0.5, backPaint, amplitude: 12, frequency: 1.5);

    // 3. Front Wave (Primary Gradient with Glow)
    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primaryColor.withOpacity(0.9), primaryColor],
      ).createShader(Rect.fromLTWH(0, yOffset, size.width, size.height - yOffset))
      ..style = PaintingStyle.fill;
    _drawWave(canvas, size, yOffset, animationValue, frontPaint, amplitude: 10, frequency: 1.0);

    // 4. Premium Outer Ring (Animated Glow)
    final borderPaint = Paint()
      ..shader = SweepGradient(
        colors: [primaryColor.withOpacity(0.1), primaryColor, primaryColor.withOpacity(0.1)],
        stops: const [0.0, 0.5, 1.0],
        transform: GradientRotation(animationValue * 2 * math.pi),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    // Progress Arc Glow
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      borderPaint,
    );
    
    // Static outer thin border
    final thinBorder = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius - 1, thinBorder);
  }

  void _drawWave(Canvas canvas, Size size, double yOffset, double anim, Paint paint, {required double amplitude, required double frequency}) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, yOffset);

    for (double i = 0; i <= size.width; i++) {
        // Use a more organic wave function (combining two sines)
      final organicWave = math.sin((i / size.width * frequency * 2 * math.pi) + (anim * 2 * math.pi)) * amplitude
                        + math.cos((i / size.width * frequency * 1.5 * math.pi) - (anim * 1.2 * math.pi)) * (amplitude / 3);
      path.lineTo(i, yOffset + organicWave);
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PremiumWavePainter oldDelegate) => true;
}

class FadeCelebration extends StatefulWidget {
  final int amount;
  const FadeCelebration({super.key, required this.amount});

  @override
  State<FadeCelebration> createState() => _FadeCelebrationState();
}

class _FadeCelebrationState extends State<FadeCelebration> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<double>(begin: 20, end: 0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward().then((_) => Future.delayed(const Duration(seconds: 1), () => _ctrl.reverse()));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(0, _slide.value),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.waterBlue,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppTheme.waterBlue.withOpacity(0.4), blurRadius: 20)],
              ),
              child: Text(
                'Logged ${widget.amount}ml! 💧',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
