import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  // Local UI state for segmented toggle: 0 = Favorit, 1 = Catatan Pribadi
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Consumer<RecipeState>(
        builder: (context, state, _) {
          final favorites = state.favoriteRecipes;
          final noted = state.notedRecipes;
          final items = _tab == 0 ? favorites : noted;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
            children: [
              Text(
                'Tersimpan',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Akses cepat resep favorit dan catatan modifikasi pribadimu.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // Segmented switch
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark
                      : const Color(0xFFEFE9DF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    _TabPill(
                      label: 'Favorit (${favorites.length})',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _TabPill(
                      label: 'Catatan (${noted.length})',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (items.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Text(
                          _tab == 0 ? '💛' : '📝',
                          style: const TextStyle(fontSize: 42),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _tab == 0
                              ? 'Belum ada resep favorit'
                              : 'Belum ada catatan modifikasi',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tab == 0
                              ? 'Ketuk ikon hati pada resep untuk menyimpannya di sini.'
                              : 'Buka detail resep lalu tulis tips atau modifikasi versimu sendiri.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...items.map((recipe) {
                  final note = state.getNote(recipe.id);
                  final fav = state.isFavorite(recipe.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RecipeCard(
                          recipe: recipe,
                          isFavorite: fav,
                          hasNote: note != null,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailPage(recipe: recipe),
                            ),
                          ),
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
                        if (_tab == 1 && note != null)
                          Container(
                            margin: const EdgeInsets.only(
                              top: 6,
                              left: 8,
                              right: 8,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.warning.withValues(alpha: 0.14)
                                  : AppColors.warningSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.sticky_note_2_rounded,
                                  size: 16,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    note.content,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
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

class _TabPill extends StatelessWidget {
  const _TabPill({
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
