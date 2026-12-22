import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../theme/app_theme.dart';
import '../widgets/date_strip.dart';
import '../widgets/habit_card.dart';
import 'habit_detail_page.dart';
import 'habit_form_page.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Local UI state for segmented toggle ('Hari Ini' vs 'Ringkasan')
  int _viewMode = 0;

  void _openHabitDetail(BuildContext context, Habit habit) {
    // Bab XIV Tabel 14.2: Passing object model (Habit) via constructor.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HabitDetailPage(habit: habit),
      ),
    );
  }

  Future<void> _openCreateHabit(BuildContext context) async {
    final created = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => const HabitFormPage()),
    );
    if (!context.mounted || created == null) return;
    context.read<HabitState>().addHabit(created);
    context.read<AccountState>().logCustomActivity(
          'Menambah kebiasaan "${created.title}"',
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Modul 7: context.select rebuilds only when currentUser changes.
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const SizedBox.shrink();

    final firstName = user.name.trim().split(' ').first;
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // Top Header (Menu, Notification, Activity Badge, Avatar)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _HeaderIconButton(
                        icon: Icons.menu_rounded,
                        tooltip: 'Menu',
                        onTap: () => Scaffold.of(context).openDrawer(),
                      ),
                      const Spacer(),
                      // Modul 7: Selector only rebuilds badge when activities count changes.
                      Selector<AccountState, int>(
                        selector: (_, s) => s.activities.length,
                        builder: (context, count, _) => InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HistoryPage(),
                            ),
                          ),
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.history_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Consumer<HabitState>(
                        builder: (context, habitState, _) => _HeaderIconButton(
                          icon: habitState.reminderEnabled
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                          tooltip: 'Pengingat',
                          showDot: habitState.reminderEnabled,
                          onTap: () {
                            final next = !habitState.reminderEnabled;
                            context.read<HabitState>().setReminderEnabled(next);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  next
                                      ? 'Pengingat harian diaktifkan (simulasi FCM)'
                                      : 'Pengingat harian dijeda',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            context.read<HabitState>().setActiveTab(3),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Halo, $firstName 👋',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ayo bangun kebiasaan baik hari ini!',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Segmented switch ('Hari Ini' / 'Ringkasan')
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
                        _SegmentPill(
                          label: 'Hari Ini',
                          selected: _viewMode == 0,
                          onTap: () => setState(() => _viewMode = 0),
                        ),
                        _SegmentPill(
                          label: 'Ringkasan',
                          selected: _viewMode == 1,
                          onTap: () => setState(() => _viewMode = 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content driven by HabitState
          SliverToBoxAdapter(
            child: Consumer<HabitState>(
              builder: (context, habitState, _) {
                final dates = habitState.getLastSevenDays();
                final completed = habitState.getCompletedCount();
                final total = habitState.habits.length;
                final rate = habitState.getCompletionRate();
                final percent = (rate * 100).round();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    DateStrip(
                      dates: dates,
                      selectedDate: habitState.selectedDate,
                      onSelected: (date) =>
                          context.read<HabitState>().setSelectedDate(date),
                    ),
                    const SizedBox(height: 16),

                    // Royal Blue Progress Banner (Routiner signature!)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryLight, AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              height: 56,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: rate,
                                    strokeWidth: 5,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.24),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '$percent%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    percent >= 100
                                        ? 'Semua target tercapai! 🎉'
                                        : percent >= 50
                                            ? 'Progres bagus, lanjutkan! 🔥'
                                            : 'Target harianmu menanti! 💪',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$completed dari $total kebiasaan selesai',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Soal F: Daily Motivational Quote Card (ready for REST API)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primary
                                          .withValues(alpha: 0.18)
                                      : AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.format_quote_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '"${habitState.currentQuote.text}"',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '— ${habitState.currentQuote.author}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? AppColors.textSecondaryDark
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Kutipan lainnya',
                                onPressed: () =>
                                    context.read<HabitState>().nextQuote(),
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Section header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Text(
                            _viewMode == 0
                                ? 'Kebiasaan'
                                : 'Ringkasan Mingguan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _viewMode == 0
                                ? _openCreateHabit(context)
                                : context.read<HabitState>().setActiveTab(2),
                            child: Text(
                              _viewMode == 0 ? '+ TAMBAH' : 'LIHAT SEMUA',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 6),

                    if (habitState.habits.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.inbox_outlined,
                                size: 48,
                                color: AppColors.textSecondaryLight,
                              ),
                              const SizedBox(height: 8),
                              const Text('Belum ada kebiasaan.'),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => _openCreateHabit(context),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Tambah Kebiasaan'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (_viewMode == 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: habitState.habits.map((habit) {
                            final progress = habitState.getProgress(habit.id);
                            final done = habitState.isHabitCompleted(habit.id);
                            final streak = habitState.getStreak(habit.id);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: HabitCard(
                                habit: habit,
                                progress: progress,
                                isCompleted: done,
                                streak: streak,
                                onTap: () => _openHabitDetail(context, habit),
                                onActionTap: () {
                                  final state = context.read<HabitState>();
                                  final wasDone =
                                      state.isHabitCompleted(habit.id);
                                  state.incrementProgress(habit.id);
                                  final nowDone =
                                      state.isHabitCompleted(habit.id);
                                  if (!wasDone && nowDone) {
                                    context
                                        .read<AccountState>()
                                        .logCustomActivity(
                                          'Menyelesaikan "${habit.title}"',
                                        );
                                  }
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _WeeklySummaryList(habitState: habitState),
                      ),

                    // Bottom padding for floating bottom nav bar
                    const SizedBox(height: 100),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20),
              if (showDot)
                Positioned(
                  top: 8,
                  right: 9,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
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
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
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

class _WeeklySummaryList extends StatelessWidget {
  const _WeeklySummaryList({required this.habitState});

  final HabitState habitState;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: habitState.habits.map((habit) {
        final daysDone = habitState.getCompletedDaysThisWeekForHabit(habit.id);
        final ratio = habit.targetPerWeek == 0
            ? 0.0
            : (daysDone / habit.targetPerWeek).clamp(0.0, 1.0);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HabitDetailPage(habit: habit),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(habit.icon, color: habit.color, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            habit.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '$daysDone / ${habit.targetPerWeek} hari',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ratio >= 1.0
                                ? AppColors.success
                                : habit.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: habit.color.withValues(alpha: 0.14),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          ratio >= 1.0 ? AppColors.success : habit.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
