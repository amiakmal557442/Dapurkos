import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../pages/edit_profile_page.dart';
import '../pages/history_page.dart';
import '../pages/login_page.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../state/theme_state.dart';
import '../theme/app_theme.dart';

Future<void> showLogoutConfirmDialog(
  BuildContext context, {
  bool closeDrawerFirst = false,
}) async {
  // Capture Navigator & providers BEFORE closing drawer or awaiting showDialog,
  // because closing the drawer unmounts AppDrawer's BuildContext.
  final navigator = Navigator.of(context);
  final account = context.read<AccountState>();
  final recipeState = context.read<RecipeState>();

  if (closeDrawerFirst) {
    navigator.pop();
  }

  final shouldLogout = await showDialog<bool>(
    context: navigator.context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text(
          'Apakah Anda ingin keluar dan kembali ke halaman login?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 42),
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      );
    },
  );

  if (shouldLogout == true) {
    recipeState.setActiveTab(0);
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => route.isFirst,
    );
    account.logout();
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const Drawer(child: SizedBox.shrink());

    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            currentAccountPicture: CircleAvatar(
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
            accountName: Text(
              user.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            accountEmail: Text('${user.nim} | ${user.email}'),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded),
            title: const Text('Beranda'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_rounded, color: AppColors.danger),
            title: const Text('Resep Favorit'),
            trailing: Selector<RecipeState, int>(
              selector: (_, s) => s.favoriteCount,
              builder: (_, count, _) => _DrawerBadge(
                count: count,
                color: AppColors.danger,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              context.read<RecipeState>().setActiveTab(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit_rounded),
            title: const Text('Edit Profil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfilePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: const Text('Riwayat Aktivitas'),
            trailing: Selector<AccountState, int>(
              selector: (_, s) => s.activities.length,
              builder: (_, count, _) => _DrawerBadge(
                count: count,
                color: AppColors.primary,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
            },
          ),
          const Divider(height: 1),
          // Modul 7 Tugas Mandiri: Consumer<ThemeState> + context.read onChanged
          Consumer<ThemeState>(
            builder: (context, theme, _) => SwitchListTile(
              secondary: Icon(
                theme.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              title: const Text('Mode Gelap'),
              value: theme.isDark,
              onChanged: (value) => context.read<ThemeState>().setDark(value),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
            title: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.danger),
            ),
            onTap: () => showLogoutConfirmDialog(context, closeDrawerFirst: true),
          ),
        ],
      ),
    );
  }
}

class _DrawerBadge extends StatelessWidget {
  const _DrawerBadge({
    required this.count,
    required this.color,
  });

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
