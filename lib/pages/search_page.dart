
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../state/meal_state.dart';
import '../state/theme_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_page.dart';
import 'meal_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _searchController.text =
        context.read<RecipeState>().searchQuery;

    _restoreLastCategory();
  }

  // =========================
  // RESTORE LAST CATEGORY
  // =========================

  Future<void> _restoreLastCategory() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final savedCategory =
        prefs.getString('last_category') ?? 'semua';

    RecipeCategory? category;

    if (savedCategory != 'semua') {
      for (final item in RecipeCategory.values) {
        if (item.name == savedCategory) {
          category = item;
          break;
        }
      }
    }

    context.read<RecipeState>().setSelectedCategory(category);
  }

  // =========================
  // SAVE CATEGORY
  // =========================

  Future<void> _selectCategory(RecipeCategory? category) async {
    context.read<RecipeState>().setSelectedCategory(category);

    await context.read<ThemeState>().setLastCategory(
          category?.name ?? 'semua',
        );
  }

  // =========================
  // SEARCH
  // =========================

  void _searchApi(String keyword) {
    if (keyword.trim().isEmpty) return;

    context.read<MealState>().searchMeals(keyword);
    context.read<RecipeState>().addRecentSearch(keyword);
  }

  void _applyRecentSearch(String term) {
    _searchController.text = term;

    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );

    context.read<RecipeState>().setSearchQuery(term);
    _searchApi(term);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Consumer<RecipeState>(
        builder: (context, state, _) {
          final results = state.filteredRecipes;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
            children: [
              Text(
                'Cari Resep',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cari resep lokal atau temukan inspirasi dari TheMealDB.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // SEARCH FIELD
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  context.read<RecipeState>().setSearchQuery(value);
                },
                onSubmitted: _searchApi,
                decoration: InputDecoration(
                  hintText: 'Contoh: telur, chicken, pasta...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();

                            context
                                .read<RecipeState>()
                                .setSearchQuery('');

                            context.read<MealState>().clearSearch();
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                          ),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 14),

              // BUDGET FILTER
              Text(
                'Batas Budget',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Semua',
                      selected: state.maxBudget == null,
                      onTap: () {
                        context
                            .read<RecipeState>()
                            .setMaxBudget(null);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 10rb',
                      selected: state.maxBudget == 10000,
                      onTap: () {
                        context
                            .read<RecipeState>()
                            .setMaxBudget(10000);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 12rb',
                      selected: state.maxBudget == 12000,
                      onTap: () {
                        context
                            .read<RecipeState>()
                            .setMaxBudget(12000);
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 25rb',
                      selected: state.maxBudget == 25000,
                      onTap: () {
                        context
                            .read<RecipeState>()
                            .setMaxBudget(25000);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // CATEGORY FILTER
              Text(
                'Kategori',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: state.selectedCategory == null,
                    onTap: () => _selectCategory(null),
                  ),
                  ...RecipeCategory.values.map(
                    (cat) => _FilterChip(
                      label: '${cat.emoji} ${cat.label}',
                      selected: state.selectedCategory == cat,
                      onTap: () => _selectCategory(cat),
                    ),
                  ),
                ],
              ),

              // RECENT SEARCHES
              if (state.recentSearches.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'Pencarian Terakhir',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        context
                            .read<RecipeState>()
                            .clearRecentSearches();
                      },
                      child: const Text(
                        'Hapus Semua',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: state.recentSearches.map(
                    (term) => InputChip(
                      label: Text(term),
                      onPressed: () => _applyRecentSearch(term),
                      onDeleted: () {
                        context
                            .read<RecipeState>()
                            .removeRecentSearch(term);
                      },
                    ),
                  ).toList(),
                ),
              ],

              const SizedBox(height: 20),

              // LOCAL RECIPES
              Row(
                children: [
                  Text(
                    'Resep DapurKos',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${results.length} resep',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (results.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(
                      child: Text('Resep lokal tidak ditemukan.'),
                    ),
                  ),
                )
              else
                ...results.map((recipe) {
                  final fav = state.isFavorite(recipe.id);
                  final hasNote = state.getNote(recipe.id) != null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RecipeCard(
                      recipe: recipe,
                      isFavorite: fav,
                      hasNote: hasNote,
                      onTap: () {
                        if (state.searchQuery.trim().isNotEmpty) {
                          state.addRecentSearch(state.searchQuery);
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailPage(
                              recipe: recipe,
                            ),
                          ),
                        );
                      },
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
                }),

              const SizedBox(height: 24),

              // THEMEALDB
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Inspirasi TheMealDB',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.public_rounded,
                    size: 17,
                    color: AppColors.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Consumer<MealState>(
                builder: (context, mealState, _) {
                  if (mealState.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (mealState.errorMessage != null) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              mealState.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: () {
                                _searchApi(_searchController.text);
                              },
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (mealState.meals.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Center(
                          child: Text(
                            'Masukkan kata kunci lalu tekan Enter untuk mencari resep dari TheMealDB.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: mealState.meals.map((meal) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              meal.imageUrl,
                              width: 76,
                              height: 76,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 76,
                                  height: 76,
                                  child: Icon(Icons.restaurant),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            meal.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${meal.category} • ${meal.area}',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MealDetailPage(
                                  mealId: meal.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// =========================
// FILTER CHIP
// =========================

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark
                    ? AppColors.borderDark
                    : AppColors.borderLight),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
          ),
        ),
      ),
    );
  }
}
