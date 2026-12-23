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
      MaterialPageRoute(builder: (_) => const RecipeFormPage()),
    );
    if (!context.mounted || created == null) return;
    context.read<RecipeState>().addRecipe(created);
    context.read<AccountState>().logCustomActivity(
          'Menambah resep "${created.name}"',
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Resep "${created.name}" berhasil ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Guard against null currentUser during logout transition (Modul 7).
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const Scaffold();

    final tabIndex = context.select<RecipeState, int>((s) => s.activeTabIndex);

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
