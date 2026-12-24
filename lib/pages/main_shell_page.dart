import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_bottom_nav.dart';

import 'favorites_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'recipe_form_page.dart';
import 'search_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  DateTime? _lastBackPressed;

  void _handleBack(int tabIndex) {
    // Jika bukan di Home, kembali ke Home terlebih dahulu.
    if (tabIndex != 0) {
      _lastBackPressed = null;
      context.read<RecipeState>().setActiveTab(0);
      return;
    }

    final now = DateTime.now();

    // Tekan kedua dalam waktu 2 detik.
    if (_lastBackPressed != null &&
        now.difference(_lastBackPressed!) <
            const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }

    // Simpan waktu penekanan pertama.
    _lastBackPressed = now;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Tekan sekali lagi untuk keluar.',
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openCreateRecipe(BuildContext context) async {
    final created = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(
        builder: (_) => const RecipeFormPage(),
      ),
    );

    if (!context.mounted || created == null) return;

    final recipeState = context.read<RecipeState>();
    final accountState = context.read<AccountState>();
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );

    try {
      await recipeState.addRecipe(created);

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      accountState.logCustomActivity(
        'Menambah resep "${created.name}"',
      );

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Resep "${created.name}" berhasil ditambahkan',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      debugPrint('Gagal menambahkan resep: $e');

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menambahkan resep. Periksa koneksi dan coba lagi.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, User?>(
      (s) => s.currentUser,
    );

    if (user == null) return const Scaffold();

    final tabIndex = context.select<RecipeState, int>(
      (s) => s.activeTabIndex,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        _handleBack(tabIndex);
      },
      child: Scaffold(
        extendBody: true,
        drawer: const AppDrawer(),
        body: IndexedStack(
          index: tabIndex,
          children: const [
            HomePage(),
            SearchPage(),
            FavoritesPage(),
            ProfilePage(),
          ],
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: tabIndex,
          onTabSelected: (index) {
            _lastBackPressed = null;
            context.read<RecipeState>().setActiveTab(index);
          },
          onAddPressed: () => _openCreateRecipe(context),
        ),
      ),
    );
  }
}