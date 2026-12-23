import 'package:flutter/material.dart';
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

class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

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

    // Tampilkan indikator loading selama penyimpanan.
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
      // Tunggu proses penyimpanan selesai.
      await recipeState.addRecipe(created);

      if (!context.mounted) return;

      // Tutup dialog loading.
      Navigator.of(context, rootNavigator: true).pop();

      // Catat aktivitas setelah penyimpanan berhasil.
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

      // Tutup dialog loading ketika terjadi error.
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
    // Guard terhadap currentUser null saat logout.
    final user = context.select<AccountState, User?>(
      (s) => s.currentUser,
    );

    if (user == null) return const Scaffold();

    final tabIndex = context.select<RecipeState, int>(
      (s) => s.activeTabIndex,
    );

    return Scaffold(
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
        onTabSelected: (index) =>
            context.read<RecipeState>().setActiveTab(index),
        onAddPressed: () => _openCreateRecipe(context),
      ),
    );
  }
}