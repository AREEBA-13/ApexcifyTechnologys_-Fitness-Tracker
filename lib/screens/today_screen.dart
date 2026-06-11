import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/activity_logs_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/goals_provider.dart';
import '../providers/profile_provider.dart';
import '../models/activity_log.dart';
import '../widgets/activity_node.dart';
import '../widgets/summary_card.dart';
import '../widgets/weekly_chart.dart';
import '../widgets/goal_rings.dart';
import '../theme/app_theme.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({Key? key}) : super(key: key);

  static const _quotes = [
    'The only bad workout is the one that didn\'t happen.',
    'Your body can stand almost anything. It\'s your mind you have to convince.',
    'Small steps every day lead to big changes.',
    'Progress, not perfection.',
    'The hardest step is always the first one.',
    'Consistency is the key to transformation.',
    'You don\'t have to be extreme, just consistent.',
    'Take care of your body. It\'s the only place you have to live.',
    'Fitness is not about being better than someone else.',
    'The secret of getting ahead is getting started.',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final logsAsync = ref.watch(activityLogsStreamProvider);
    final goalsAsync = ref.watch(goalsProvider);
    final profileAsync = ref.watch(profileProvider);
    final logs = logsAsync.valueOrNull ?? [];
    final quote = _quotes[DateTime.now().day % _quotes.length];

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppTheme.primaryTeal,
          onRefresh: () async {
            HapticFeedback.mediumImpact();
            ref.invalidate(activityLogsStreamProvider);
            ref.invalidate(profileProvider);
            ref.invalidate(goalsProvider);
            await Future.delayed(const Duration(milliseconds: 800));
          },
          child: CustomScrollView(
            slivers: [
              // ─── 1. Gradient Header ───
              SliverToBoxAdapter(
                child: _buildGradientHeader(context, profileAsync, stats, quote),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // ─── 2. Goal Progress Rings ───
              SliverToBoxAdapter(
                child: goalsAsync.maybeWhen(
                  data: (goals) => GoalRings(
                    steps: stats.todaySteps,
                    stepsGoal: goals?.steps.toDouble() ?? 10000,
                    calories: stats.todayCalories,
                    caloriesGoal: goals?.calories.toDouble() ?? 500,
                    water: stats.todayWater,
                    waterGoal: goals?.water.toDouble() ?? 2000,
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // ─── 3. Summary Carousel ───
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    children: [
                      SummaryCard(
                        title: 'Steps',
                        numericValue: stats.todaySteps,
                        icon: Icons.directions_walk,
                        color: AppTheme.primaryTeal,
                        onTap: () => _showDetailSheet(context, logs, 'steps'),
                      ),
                      SummaryCard(
                        title: 'Distance',
                        numericValue: stats.todayDistanceKm,
                        suffix: ' km',
                        decimals: 2,
                        icon: Icons.route,
                        color: AppTheme.primaryTeal,
                      ),
                      SummaryCard(
                        title: 'Calories',
                        numericValue: stats.todayCalories,
                        suffix: ' kcal',
                        icon: Icons.local_fire_department,
                        color: AppTheme.accentCoral,
                        onTap: () => _showDetailSheet(context, logs, 'calories'),
                      ),
                      SummaryCard(
                        title: 'Water',
                        numericValue: stats.todayWater,
                        suffix: ' ml',
                        icon: Icons.water_drop,
                        color: AppTheme.accentSkyBlue,
                        onTap: () => _showDetailSheet(context, logs, 'water'),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // ─── 4. Weekly Chart ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: WeeklyChart(weeklySteps: stats.weeklySteps),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // ─── 5. Timeline Header ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    'Today\'s Timeline',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontSize: 20),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // ─── 6. Timeline Entries ───
              logsAsync.when(
                data: (allLogs) {
                  final now = DateTime.now();
                  final todayLogs = allLogs.where((log) =>
                    log.timestamp.year == now.year &&
                    log.timestamp.month == now.month &&
                    log.timestamp.day == now.day
                  ).toList();

                  if (todayLogs.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Column(
                          children: [
                            Icon(Icons.self_improvement,
                                size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'Nothing logged yet today',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap the Log tab below to\nadd your first activity!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final log = todayLogs[index];
                        double progress = 0.5;

                        goalsAsync.whenData((goals) {
                          if (goals != null) {
                            if (log.type == 'steps' && goals.steps > 0) {
                              progress = (log.value / goals.steps).clamp(0, 1);
                            } else if (log.type == 'calories' && goals.calories > 0) {
                              progress = (log.value / goals.calories).clamp(0, 1);
                            } else if (log.type == 'water' && goals.water > 0) {
                              progress = (log.value / goals.water).clamp(0, 1);
                            }
                          }
                        });

                        return Dismissible(
                          key: Key(log.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentCoral.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete_outline,
                                color: AppTheme.accentCoral, size: 28),
                          ),
                          confirmDismiss: (_) async {
                            HapticFeedback.mediumImpact();
                            return await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Activity'),
                                content: const Text('Are you sure you want to delete this log entry?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.accentCoral,
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (_) {
                            ref.read(activityLogsProvider.notifier).deleteLog(log.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Activity deleted'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          },
                          child: ActivityNode(log: log, progress: progress),
                        );
                      },
                      childCount: todayLogs.length,
                    ),
                  );
                },
                loading: () => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildSkeletonLoader(),
                  ),
                ),
                error: (err, stack) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.wifi_off, size: 48, color: AppTheme.accentCoral),
                          const SizedBox(height: 8),
                          Text(
                            'Could not load activities',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom padding for floating nav bar
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Gradient Header ───
  Widget _buildGradientHeader(
      BuildContext context, AsyncValue profileAsync, DashboardStats stats, String quote) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00897B), Color(0xFF004D40)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: profileAsync.maybeWhen(
                  data: (profile) => Text(
                    profile != null
                        ? 'Good day, ${profile.name.replaceAll(RegExp(r'[^\p{L}\p{N}\s\-\.\x27]', unicode: true), '').trim().split(' ').first}!'
                        : 'Daily Pulse',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  orElse: () => const Text(
                    'Daily Pulse',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              if (stats.streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: AppTheme.accentCoral, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${stats.streak}d streak',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Here\'s your activity for today',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '"$quote"',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Tap-to-Expand Bottom Sheet ───
  void _showDetailSheet(BuildContext context, List<ActivityLog> allLogs, String type) {
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    final filtered = allLogs.where((l) =>
      l.type == type &&
      l.timestamp.year == now.year &&
      l.timestamp.month == now.month &&
      l.timestamp.day == now.day
    ).toList();

    final typeLabels = {
      'steps': 'Steps',
      'calories': 'Calories',
      'water': 'Water',
      'workout': 'Workout',
      'sleep': 'Sleep',
      'heartRate': 'Heart Rate',
    };
    final units = {
      'steps': ' steps',
      'calories': ' kcal',
      'water': ' ml',
      'workout': ' kcal burned',
      'sleep': ' hrs',
      'heartRate': ' bpm',
    };

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppTheme.surface,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${typeLabels[type] ?? type} Breakdown',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No ${typeLabels[type]?.toLowerCase()} entries today',
                      style: const TextStyle(color: AppTheme.textLight),
                    ),
                  ),
                )
              else ...[
                ...filtered.map((log) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Text(
                        DateFormat('hh:mm a').format(log.timestamp),
                        style: const TextStyle(fontSize: 13, color: AppTheme.textLight),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          '${log.value.toInt()}${units[type] ?? ''}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      if (log.notes != null && log.notes!.isNotEmpty)
                        Text(
                          log.notes!,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                        ),
                    ],
                  ),
                )),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '${filtered.fold<double>(0, (sum, l) => sum + l.value).toInt()}${units[type] ?? ''}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ─── Skeleton Loader ───
  Widget _buildSkeletonLoader() {
    return Column(
      children: List.generate(3, (i) => const _SkeletonCard()),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 0.7).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: _anim.value),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      width: 80,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: _anim.value),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: _anim.value * 0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
