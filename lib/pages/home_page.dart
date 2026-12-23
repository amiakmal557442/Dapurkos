import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'history_page.dart';
import 'recipe_detail_page.dart';
import 'recipe_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openDetail(BuildContext context, Recipe recipe) {
    // Bab XIV Tabel 14.2: Passing object model (Recipe) via constructor.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
    );
  }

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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const SizedBox.shrink();

    final firstName = user.name.trim().split(' ').first;
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar: Menu, Activity Badge, Avatar
                  Row(
                    children: [
                      Tooltip(
                        message: 'Menu',
                        child: InkWell(
                          onTap: () => Scaffold.of(context).openDrawer(),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                              ),
                            ),
                            child: const Icon(Icons.menu_rounded, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'DapurKos',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                        ),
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
                      GestureDetector(
                        onTap: () =>
                            context.read<RecipeState>().setActiveTab(3),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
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
                    'Mau masak hemat apa hari ini?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Search shortcut bar -> opens Cari tab
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.read<RecipeState>().setActiveTab(1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Cari resep, kategori, atau bahan...',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Consumer<RecipeState>(
              builder: (context, recipeState, _) {
                final featured = recipeState.budgetRecipes;
                final list = recipeState.selectedCategory == null
                    ? recipeState.recipes
                    : recipeState.recipes
                        .where(
                          (r) => r.category == recipeState.selectedCategory,
                        )
                        .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Warm promo banner
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () {
                          final state = context.read<RecipeState>();
                          state.setMaxBudget(12000);
                          state.setActiveTab(1);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primaryLight,
                                AppColors.primary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.28),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'RAMAH KANTONG',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Menu Akhir Bulan ≤ Rp 12rb',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${featured.length} resep simpel siap dimasak hari ini',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.88),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '🍛',
                                  style: TextStyle(fontSize: 32),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Featured horizontal carousel
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Rekomendasi Anak Kos',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              final state = context.read<RecipeState>();
                              state.setMaxBudget(12000);
                              state.setActiveTab(1);
                            },
                            child: const Text(
                              'LIHAT SEMUA',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 214,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: featured.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final recipe = featured[index];
                          final fav = recipeState.isFavorite(recipe.id);
                          return RecipeFeaturedCard(
                            recipe: recipe,
                            isFavorite: fav,
                            onTap: () => _openDetail(context, recipe),
                            onFavoriteTap: () {
                              context
                                  .read<RecipeState>()
                                  .toggleFavorite(recipe.id);
                              context.read<AccountState>().logCustomActivity(
                                    fav
                                        ? 'Menghapus "${recipe.name}" dari favorit'
                                        : 'Menyimpan "${recipe.name}" ke favorit',
                                  );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Category chips
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Kategori Resep',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _CategoryPill(
                            label: 'Semua',
                            emoji: '🍽️',
                            selected: recipeState.selectedCategory == null,
                            onTap: () => context
                                .read<RecipeState>()
                                .setSelectedCategory(null),
                          ),
                          ...RecipeCategory.values.map(
                            (cat) => Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: _CategoryPill(
                                label: cat.label,
                                emoji: cat.emoji,
                                selected: recipeState.selectedCategory == cat,
                                onTap: () => context
                                    .read<RecipeState>()
                                    .setSelectedCategory(cat),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // All recipes list
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              recipeState.selectedCategory == null
                                  ? 'Semua Resep'
                                  : 'Resep ${recipeState.selectedCategory!.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openCreateRecipe(context),
                            child: const Text(
                              '+ TAMBAH',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: list.map((recipe) {
                          final fav = recipeState.isFavorite(recipe.id);
                          final hasNote = recipeState.getNote(recipe.id) != null;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RecipeCard(
                              recipe: recipe,
                              isFavorite: fav,
                              hasNote: hasNote,
                              onTap: () => _openDetail(context, recipe),
                              onFavoriteTap: () {
                                context
                                    .read<RecipeState>()
                                    .toggleFavorite(recipe.id);
                                context.read<AccountState>().logCustomActivity(
                                      fav
                                          ? 'Menghapus "${recipe.name}" dari favorit'
                                          : 'Menyimpan "${recipe.name}" ke favorit',
                                    );
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),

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

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
