import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../state/account_state.dart';
import '../state/recipe_state.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_image.dart';
import 'recipe_form_page.dart';

class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.recipe,
  });

  final Recipe recipe;

  @override
  State<RecipeDetailPage> createState() =>
      _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  final Set<int> _checkedIngredients = {};

  bool _isDeleting = false;
  bool _isFavoriting = false;

  Future<void> _editRecipe(Recipe current) async {
    final recipeState = context.read<RecipeState>();

    if (!recipeState.canEditRecipe(current.id)) return;

    final updated = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeFormPage(
          existingRecipe: current,
        ),
      ),
    );

    if (!mounted || updated == null) return;

    try {
      await recipeState.updateRecipe(updated);

      if (!mounted) return;

      setState(() => _checkedIngredients.clear());

      context.read<AccountState>().logCustomActivity(
            'Memperbarui resep "${updated.name}"',
          );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Resep "${updated.name}" diperbarui',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui resep: $e',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(Recipe current) async {
    final recipeState = context.read<RecipeState>();

    if (_isDeleting ||
        !recipeState.canEditRecipe(current.id)) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Resep'),
        content: Text(
          'Yakin ingin menghapus "${current.name}"? '
          'Resep yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || shouldDelete != true) return;

    setState(() => _isDeleting = true);

    try {
      final accountState = context.read<AccountState>();

      await recipeState.deleteRecipe(current.id);

      if (!mounted) return;

      accountState.logCustomActivity(
        'Menghapus resep "${current.name}"',
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus resep: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  Future<void> _toggleFavorite(Recipe current) async {
    if (_isFavoriting) return;

    final recipeState = context.read<RecipeState>();
    final accountState = context.read<AccountState>();
    final wasFavorite = recipeState.isFavorite(current.id);

    setState(() => _isFavoriting = true);

    try {
      await recipeState.toggleFavorite(current.id);

      if (!mounted) return;

      accountState.logCustomActivity(
        wasFavorite
            ? 'Menghapus "${current.name}" dari favorit'
            : 'Menyimpan "${current.name}" ke favorit',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal memperbarui favorit. Coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isFavoriting = false);
      }
    }
  }

  Future<void> _openNoteSheet(
    Recipe current,
    RecipeNote? existingNote,
  ) async {
    final recipeState = context.read<RecipeState>();
    final accountState = context.read<AccountState>();

    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteEditorSheet(
        recipeName: current.name,
        existingNote: existingNote,
      ),
    );

    if (!mounted || saved == null) return;

    try {
      if (saved.trim().isEmpty) {
        await recipeState.deleteNote(current.id);

        if (!mounted) return;

        accountState.logCustomActivity(
          'Menghapus catatan pada "${current.name}"',
        );
      } else {
        await recipeState.saveNote(current.id, saved);

        if (!mounted) return;

        accountState.logCustomActivity(
          'Menyimpan catatan pada "${current.name}"',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan catatan. Coba lagi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<RecipeState>(
      builder: (context, recipeState, _) {
        final current =
            recipeState.getRecipeById(widget.recipe.id) ??
                widget.recipe;

        final isFav = recipeState.isFavorite(current.id);
        final note = recipeState.getNote(current.id);
        final canEdit = recipeState.canEditRecipe(current.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Resep'),
            actions: [
              IconButton(
                tooltip: isFav
                    ? 'Hapus favorit'
                    : 'Simpan favorit',
                onPressed: _isFavoriting
                    ? null
                    : () => _toggleFavorite(current),
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.danger : null,
                ),
              ),
              if (canEdit) ...[
                IconButton(
                  tooltip: 'Edit resep',
                  onPressed: _isDeleting
                      ? null
                      : () => _editRecipe(current),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus resep',
                  onPressed: _isDeleting
                      ? null
                      : () => _confirmDelete(current),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              20, 8, 20, 36,
            ),
            children: [
              // RECIPE HEADER
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      current.accentColor.withValues(
                        alpha: 0.92,
                      ),
                      current.accentColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // Hero food photo
                    SizedBox(
                      height: 196,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: RecipeImage(
                              imageUrl: current.imageUrl,
                              fallbackEmoji: current.emoji,
                              fallbackBg: Colors.white.withValues(alpha: 0.2),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              emojiSize: 64,
                            ),
                          ),
                          Positioned(
                            top: 14,
                            right: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                '${current.category.emoji} ${current.category.label}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            current.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            current.description,
                            style: TextStyle(
                              color: Colors.white.withValues(
                                alpha: 0.92,
                              ),
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _HeroChip(
                                icon: Icons.schedule_rounded,
                                label: '${current.prepMinutes} menit',
                              ),
                              _HeroChip(
                                icon: Icons.payments_outlined,
                                label: current.fullFormattedCost,
                              ),
                              _HeroChip(
                                icon: Icons.people_outline_rounded,
                                label: '${current.servings} porsi',
                              ),
                              _HeroChip(
                                icon: Icons.bolt_rounded,
                                label: current.difficulty,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // CATATAN PRIBADI
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.warning.withValues(
                          alpha: 0.14,
                        )
                      : AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.warning.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.sticky_note_2_rounded,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Catatan Modifikasi Pribadi',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openNoteSheet(
                            current,
                            note,
                          ),
                          child: Text(
                            note == null ? '+ Tulis' : 'Edit',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (note == null)
                      Text(
                        'Belum ada catatan. Tambahkan tips '
                        'bumbu atau substitusi bahan versi kamu!',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : const Color(0xFF78350F),
                        ),
                      )
                    else ...[
                      Text(
                        note.content,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Diperbarui ${note.formattedDate}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // BAHAN-BAHAN
              Row(
                children: [
                  Text(
                    'Bahan-bahan',
                    style:
                        theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_checkedIngredients.length}/'
                    '${current.ingredients.length} siap',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: List.generate(
                    current.ingredients.length,
                    (i) {
                      final item = current.ingredients[i];
                      final checked =
                          _checkedIngredients.contains(i);

                      return Column(
                        children: [
                          CheckboxListTile(
                            value: checked,
                            dense: true,
                            controlAffinity:
                                ListTileControlAffinity.leading,
                            activeColor: AppColors.secondary,
                            title: Text(
                              item,
                              style: TextStyle(
                                fontSize: 13.5,
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: checked
                                    ? (isDark
                                        ? AppColors
                                            .textSecondaryDark
                                        : AppColors
                                            .textSecondaryLight)
                                    : null,
                              ),
                            ),
                            onChanged: (_) {
                              setState(() {
                                if (checked) {
                                  _checkedIngredients.remove(i);
                                } else {
                                  _checkedIngredients.add(i);
                                }
                              });
                            },
                          ),
                          if (i <
                              current.ingredients.length - 1)
                            const Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // LANGKAH MEMASAK
              Text(
                'Langkah Memasak',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              ...List.generate(current.steps.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: 10,
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: current.accentColor
                                  .withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: current.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              current.steps[i],
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// =========================
// NOTE EDITOR BOTTOM SHEET
// =========================

class _NoteEditorSheet extends StatefulWidget {
  const _NoteEditorSheet({
    required this.recipeName,
    required this.existingNote,
  });

  final String recipeName;
  final RecipeNote? existingNote;

  @override
  State<_NoteEditorSheet> createState() =>
      _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<_NoteEditorSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.existingNote?.content ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catatan Modifikasi Pribadi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tulis variasi bumbu, substitusi bahan, '
              'atau tips masak untuk "${widget.recipeName}".',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Contoh: Kurangi air agar lebih '
                    'nyemek, tambah sosis...',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (widget.existingNote != null) ...[
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: () =>
                        Navigator.pop(context, ''),
                    child: const Text('Hapus'),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        _controller.text,
                      );
                    },
                    child: const Text('Simpan Catatan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =========================
// HERO CHIP
// =========================

class _HeroChip extends StatelessWidget {
  const _HeroChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}