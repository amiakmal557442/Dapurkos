import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_page.dart';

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
    _searchController.text = context.read<RecipeState>().searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyRecentSearch(String term) {
    _searchController.text = term;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    context.read<RecipeState>().setSearchQuery(term);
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
                'Cari berdasarkan nama, kategori, atau bahan yang ada di kos.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // Search field
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) =>
                    context.read<RecipeState>().setSearchQuery(value),
                onSubmitted: (value) =>
                    context.read<RecipeState>().addRecentSearch(value),
                decoration: InputDecoration(
                  hintText: 'Contoh: telur, kangkung, pedas...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            context.read<RecipeState>().setSearchQuery('');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),

              // Budget filter chips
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
                      onTap: () =>
                          context.read<RecipeState>().setMaxBudget(null),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 10rb',
                      selected: state.maxBudget == 10000,
                      onTap: () =>
                          context.read<RecipeState>().setMaxBudget(10000),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 12rb',
                      selected: state.maxBudget == 12000,
                      onTap: () =>
                          context.read<RecipeState>().setMaxBudget(12000),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '≤ Rp 25rb',
                      selected: state.maxBudget == 25000,
                      onTap: () =>
                          context.read<RecipeState>().setMaxBudget(25000),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Category chips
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
                    onTap: () =>
                        context.read<RecipeState>().setSelectedCategory(null),
                  ),
                  ...RecipeCategory.values.map(
                    (cat) => _FilterChip(
                      label: '${cat.emoji} ${cat.label}',
                      selected: state.selectedCategory == cat,
                      onTap: () =>
                          context.read<RecipeState>().setSelectedCategory(cat),
                    ),
                  ),
                ],
              ),

              // Recent searches (Soal E: riwayat pencarian terakhir)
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
                      onPressed: () =>
                          context.read<RecipeState>().clearRecentSearches(),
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
                  children: state.recentSearches
                      .map(
                        (term) => InputChip(
                          label: Text(term),
                          onPressed: () => _applyRecentSearch(term),
                          onDeleted: () => context
                              .read<RecipeState>()
                              .removeRecentSearch(term),
                        ),
                      )
                      .toList(),
                ),
              ],

              const SizedBox(height: 20),

              Row(
                children: [
                  Text(
                    'Hasil Pencarian',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${results.length} resep',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (results.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('🍳', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 8),
                        const Text(
                          'Resep tidak ditemukan',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Coba ubah kata kunci atau reset filter budget/kategori.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            context.read<RecipeState>().resetFilters();
                          },
                          child: const Text('Reset Filter'),
                        ),
                      ],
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
                          context
                              .read<RecipeState>()
                              .addRecentSearch(state.searchQuery);
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailPage(recipe: recipe),
                          ),
                        );
                      },
                      onFavoriteTap: () {
                        context.read<RecipeState>().toggleFavorite(recipe.id);
                        context.read<AccountState>().logCustomActivity(
                              fav
                                  ? 'Menghapus "${recipe.name}" dari favorit'
                                  : 'Menyimpan "${recipe.name}" ke favorit',
                            );
                      },
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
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
