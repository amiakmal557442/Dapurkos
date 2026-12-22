import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/habit_state.dart';
import '../theme/app_theme.dart';
import '../widgets/weekly_chart_card.dart';
import 'habit_detail_page.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  int _period = 0; // 0 = Mingguan, 1 = 30 Hari (simulasi tampilan)

  static const List<String> _moodEmojis = ['😡', '😔', '😊', '😐', '🤩'];
  static const List<String> _moodLabels = [
    'Lelah',
    'Kurang',
    'Senang',
    'Biasa',
    'Semangat',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Consumer<HabitState>(
        builder: (context, habitState, _) {
          final dates = habitState.getLastSevenDays();
          final rates = habitState.getLastSevenDaysRates();
          final successRate = habitState.getWeeklySuccessPercent();
          final completed = habitState.getTotalCompletedInLastSevenDays();
          final skipped = habitState.getTotalSkippedInLastSevenDays();
          final bestStreak = habitState.getBestStreak();

          // Sort habits by streak descending for the Streak Leaderboard
          final ranked = [...habitState.habits]
            ..sort(
              (a, b) => habitState
                  .getStreak(b.id)
                  .compareTo(habitState.getStreak(a.id)),
            );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
            children: [
              Text(
                'Aktivitas & Statistik',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),

              // Period toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark
                      : const Color(0xFFEBEEF7),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    _PeriodTab(
                      label: 'Mingguan',
                      selected: _period == 0,
                      onTap: () => setState(() => _period = 0),
                    ),
                    _PeriodTab(
                      label: 'Ringkasan Streak',
                      selected: _period == 1,
                      onTap: () => setState(() => _period = 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2x2 Summary KPI Card (Routiner Activity screen style!)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.insights_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Semua Kebiasaan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '7 hari terakhir',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatMetric(
                              label: 'TINGKAT SUKSES',
                              value: '$successRate%',
                              valueColor: AppColors.success,
                            ),
                          ),
                          Expanded(
                            child: _StatMetric(
                              label: 'SELESAI',
                              value: '$completed',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatMetric(
                              label: 'STREAK TERBAIK',
                              value: '🔥 $bestStreak hari',
                              valueColor: const Color(0xFFB45309),
                            ),
                          ),
                          Expanded(
                            child: _StatMetric(
                              label: 'TERLEWAT',
                              value: '$skipped',
                              valueColor: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Smooth Line Chart Card
              WeeklyChartCard(
                dates: dates,
                rates: rates,
                bestStreak: bestStreak,
                totalCompleted: completed,
              ),
              const SizedBox(height: 14),

              // Mood Tracker Card (Routiner signature!)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Perasaan Minggu Ini',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _moodLabels[habitState.selectedMoodIndex],
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_moodEmojis.length, (i) {
                          final selected = habitState.selectedMoodIndex == i;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.read<HabitState>().setMood(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary.withValues(alpha: 0.14)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                _moodEmojis[i],
                                style: TextStyle(
                                  fontSize: selected ? 26 : 22,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Streak Leaderboard (Inspired by Routiner Leaderboard!)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          color: Color(0xFFFDE047),
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Peringkat Streak Kebiasaan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(ranked.length, (i) {
                      final habit = ranked[i];
                      final streak = habitState.getStreak(habit.id);
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == ranked.length - 1 ? 0 : 8,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HabitDetailPage(habit: habit),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: i == 0
                                          ? const Color(0xFFD97706)
                                          : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                                Icon(habit.icon, color: habit.color, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    habit.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  '🔥 $streak hari',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? AppColors.surfaceDarkElevated : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? (isDark ? Colors.white : AppColors.primary)
                  : (isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  const _StatMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
