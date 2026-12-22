import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Modul 7: context.watch<AccountState>() updates when a new account registers.
    final accountCount = context.watch<AccountState>().accounts.length;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4B56FF),
              AppColors.primary,
              AppColors.primaryDark,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ConcentricRings(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top brand row
                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    BrandMark(size: 40, inverted: true),
                                    SizedBox(width: 10),
                                    Text(
                                      'habit_tracker',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: Text(
                                    'Akun terdaftar: $accountCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              ),
                            ),

                            const SizedBox(height: 28),

                            // Floating habit preview illustration (Routiner style)
                            const _HeroHabitsShowcase(),

                            const Spacer(),
                            const SizedBox(height: 24),

                            // Tagline & Hero copy
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Habit Tracker untuk Mahasiswa',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Waktu terbaik\nmemulai adalah\nsekarang!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                height: 1.12,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Bangun kebiasaan belajar, olahraga, dan tidur teratur dengan pantauan streak harian serta statistik mingguan.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.86),
                                fontSize: 14,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Primary CTA: Masuk
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primary,
                                  minimumSize: const Size(double.infinity, 54),
                                ),
                                onPressed: () => _openLogin(context),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Mulai Sekarang',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Secondary CTA: Daftar
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.45),
                                    width: 1.4,
                                  ),
                                  minimumSize: const Size(double.infinity, 52),
                                ),
                                onPressed: () async {
                                  final registered =
                                      await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterPage(),
                                    ),
                                  );
                                  if (!context.mounted || registered != true) {
                                    return;
                                  }
                                  _openLogin(context);
                                },
                                child: const Text('Daftar Akun Baru'),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroHabitsShowcase extends StatelessWidget {
  const _HeroHabitsShowcase();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 256,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top-left floating habit pill
          const Positioned(
            top: 4,
            left: 0,
            child: _FloatingHabitPill(
              icon: Icons.menu_book_rounded,
              iconColor: Color(0xFF1F7A4C),
              title: 'Baca Buku',
              subtitle: '20 hal/hari',
              checked: true,
            ),
          ),
          // Top-right floating habit pill
          const Positioned(
            top: 68,
            right: 0,
            child: _FloatingHabitPill(
              icon: Icons.directions_run_rounded,
              iconColor: Color(0xFFC24D2C),
              title: 'Olahraga',
              subtitle: '30 menit',
              checked: true,
            ),
          ),
          // Middle-left streak badge
          Positioned(
            bottom: 66,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🔥', style: TextStyle(fontSize: 18)),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '7 Hari Streak',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        'Konsisten minggu ini',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Bottom-right floating sleep pill
          const Positioned(
            bottom: 0,
            right: 0,
            child: _FloatingHabitPill(
              icon: Icons.bedtime_rounded,
              iconColor: AppColors.primary,
              title: 'Tidur Teratur',
              subtitle: '22:30 WIB',
              checked: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingHabitPill extends StatelessWidget {
  const _FloatingHabitPill({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.checked,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: checked ? AppColors.primary : const Color(0xFFEEF1F7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              checked ? Icons.check_rounded : Icons.schedule_rounded,
              size: 13,
              color: checked ? Colors.white : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
