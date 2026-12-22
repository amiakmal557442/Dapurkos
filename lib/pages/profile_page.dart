import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../state/theme_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import 'edit_profile_page.dart';
import 'history_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const SizedBox.shrink();

    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
        children: [
          Row(
            children: [
              Text(
                'Profil',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit Profil',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // User header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user.nim} • ${user.role}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.email} • ${user.age} thn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Compact stats strip
          Consumer<HabitState>(
            builder: (context, habitState, _) {
              return Row(
                children: [
                  Expanded(
                    child: _ProfileMiniStat(
                      label: 'Kebiasaan',
                      value: '${habitState.habits.length}',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileMiniStat(
                      label: 'Best Streak',
                      value: '${habitState.getBestStreak()} hr',
                      color: const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileMiniStat(
                      label: '7 Hari',
                      value: '${habitState.getWeeklySuccessPercent()}%',
                      color: AppColors.success,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // Account & Settings Menu
          Text(
            'Pengaturan Akun',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _MenuIcon(
                    icon: Icons.edit_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Edit Profil',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Ubah nama, email, dan usia'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfilePage()),
                  ),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading: const _MenuIcon(
                    icon: Icons.history_rounded,
                    color: Color(0xFF7C3AED),
                  ),
                  title: const Text(
                    'Riwayat Aktivitas',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Log login, profil, dan kebiasaan'),
                  trailing: Selector<AccountState, int>(
                    selector: (_, s) => s.activities.length,
                    builder: (_, count, _) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryPage()),
                  ),
                ),
                const Divider(height: 1, indent: 68),
                Consumer<ThemeState>(
                  builder: (context, themeState, _) => SwitchListTile(
                    secondary: _MenuIcon(
                      icon: themeState.isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: const Color(0xFFD97706),
                    ),
                    title: const Text(
                      'Mode Gelap',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      themeState.isDark ? 'Tema gelap aktif' : 'Tema terang aktif',
                    ),
                    value: themeState.isDark,
                    onChanged: (value) =>
                        context.read<ThemeState>().setDark(value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Card(
            child: ListTile(
              leading: const _MenuIcon(
                icon: Icons.logout_rounded,
                color: AppColors.danger,
              ),
              title: const Text(
                'Keluar',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger,
                ),
              ),
              subtitle: const Text('Kembali ke halaman login'),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.danger,
              ),
              onTap: () => showLogoutConfirmDialog(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMiniStat extends StatelessWidget {
  const _ProfileMiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
