import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../theme/app_theme.dart';
import 'habit_form_page.dart';

/// Detail page receiving a [Habit] model object through its constructor
/// (satisfies Bab XIV Tabel 14.2 passing data model requirement).
class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({
    super.key,
    required this.habit,
  });

  final Habit habit;

  static const List<String> _dayShort = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  Future<void> _editHabit(BuildContext context, Habit current) async {
    final updated = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(
        builder: (_) => HabitFormPage(existingHabit: current),
      ),
    );
    if (!context.mounted || updated == null) return;
    context.read<HabitState>().updateHabit(updated);
    context.read<AccountState>().logCustomActivity(
          'Memperbarui kebiasaan "${updated.title}"',
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kebiasaan "${updated.title}" diperbarui')),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit current) async {
    final habitState = context.read<HabitState>();
    final accountState = context.read<AccountState>();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kebiasaan'),
        content: Text('Yakin ingin menghapus "${current.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(0, 42),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      habitState.deleteHabit(current.id);
      accountState.logCustomActivity('Menghapus kebiasaan "${current.title}"');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<HabitState>(
      builder: (context, habitState, _) {
        final current = habitState.getHabitById(habit.id) ?? habit;
        final progress = habitState.getProgress(current.id);
        final isCompleted = habitState.isHabitCompleted(current.id);
        final streak = habitState.getStreak(current.id);
        final daysDone = habitState.getCompletedDaysThisWeekForHabit(current.id);
        final weekDays = habitState.getLastSevenDays();
        final ratio = current.targetCount == 0
            ? 0.0
            : (progress / current.targetCount).clamp(0.0, 1.0);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Kebiasaan'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => _editHabit(context, current),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: () => _confirmDelete(context, current),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Hero Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      current.color.withValues(alpha: 0.9),
                      current.color,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            current.icon,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            current.category.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      current.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      current.description.isEmpty
                          ? 'Bangun konsistensi sedikit demi sedikit setiap hari.'
                          : current.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _HeroChip(
                          icon: Icons.flag_outlined,
                          label: '${current.targetPerWeek}x / minggu',
                        ),
                        _HeroChip(
                          icon: Icons.schedule_rounded,
                          label: 'Pengingat ${current.reminderTime}',
                        ),
                        _HeroChip(
                          icon: Icons.local_fire_department_rounded,
                          label: '$streak hari streak',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Today's Progress Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Progres Hari Ini',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$progress / ${current.targetCount} ${current.unit}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isCompleted
                                  ? AppColors.success
                                  : current.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 12,
                          backgroundColor: isDark
                              ? AppColors.borderDark
                              : const Color(0xFFEDF0F8),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isCompleted ? AppColors.success : current.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isCompleted
                                    ? AppColors.success
                                    : current.color,
                              ),
                              onPressed: () {
                                final state = context.read<HabitState>();
                                final wasDone =
                                    state.isHabitCompleted(current.id);
                                state.toggleHabitCompleted(current.id);
                                if (!wasDone) {
                                  context
                                      .read<AccountState>()
                                      .logCustomActivity(
                                        'Menyelesaikan "${current.title}"',
                                      );
                                }
                              },
                              icon: Icon(
                                isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.task_alt_rounded,
                              ),
                              label: Text(
                                isCompleted ? 'Selesai ✓' : 'Tandai Selesai',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () =>
                                context.read<HabitState>().incrementProgress(
                                      current.id,
                                    ),
                            child: const Text('+ Progres'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 7-Day Consistency Matrix
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Konsistensi 7 Hari Terakhir',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$daysDone/${current.targetPerWeek} target',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: weekDays.map((day) {
                          final done =
                              habitState.isHabitCompleted(current.id, day);
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context
                                .read<HabitState>()
                                .toggleHabitCompleted(current.id, day),
                            child: Column(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: done
                                        ? AppColors.success
                                        : (isDark
                                            ? AppColors.surfaceDarkElevated
                                            : const Color(0xFFF1F4FA)),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    done
                                        ? Icons.check_rounded
                                        : Icons.remove_rounded,
                                    size: 18,
                                    color: done
                                        ? Colors.white
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _dayShort[day.weekday - 1],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
