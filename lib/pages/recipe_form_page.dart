import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../theme/app_theme.dart';

class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({
    super.key,
    this.existingRecipe,
  });

  final Recipe? existingRecipe;

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _costController;
  late final TextEditingController _minutesController;
  late final TextEditingController _servingsController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _stepsController;

  late RecipeCategory _category;
  late String _difficulty;
  late String _emoji;
  late int _colorValue;

  bool get _isEditing => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();

    final e = widget.existingRecipe;

    _nameController = TextEditingController(text: e?.name ?? '');
    _descController = TextEditingController(text: e?.description ?? '');

    _costController = TextEditingController(
      text: '${e?.estimatedCost ?? 12000}',
    );

    _minutesController = TextEditingController(
      text: '${e?.prepMinutes ?? 15}',
    );

    _servingsController = TextEditingController(
      text: '${e?.servings ?? 1}',
    );

    _ingredientsController = TextEditingController(
      text: e?.ingredients.join('\n') ?? '',
    );

    _stepsController = TextEditingController(
      text: e?.steps.join('\n') ?? '',
    );

    _category = e?.category ?? RecipeCategory.nasi;
    _difficulty = e?.difficulty ?? 'Mudah';
    _emoji = e?.emoji ?? '🍳';
    _colorValue = e?.accentColorValue ?? recipeColorOptions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _costController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();

    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredientsController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final steps = _stepsController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final recipe = Recipe(
      id: widget.existingRecipe?.id ??
          'r_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _category,
      description: _descController.text.trim().isEmpty
          ? 'Resep hemat andalan anak kos.'
          : _descController.text.trim(),
      ingredients: ingredients,
      steps: steps,
      imageUrl: widget.existingRecipe?.imageUrl,
      emoji: _emoji,
      prepMinutes: int.parse(_minutesController.text.trim()),
      estimatedCost: int.parse(_costController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      difficulty: _difficulty,
      accentColorValue: _colorValue,
    );

    Navigator.pop(context, recipe);
  }

  String? _validateNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');

    if (number == null || number <= 0) {
      return 'Harus > 0';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Resep' : 'Tambah Resep Baru',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Live preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(_colorValue).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Color(_colorValue).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _emoji,
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameController.text.trim().isEmpty
                                ? 'Pratinjau Resep'
                                : _nameController.text.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${_category.label} • ${_minutesController.text} mnt • $_difficulty',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              TextFormField(
                controller: _nameController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nama Resep',
                  hintText: 'Contoh: Nasi Telur Pontianak',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama resep wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat',
                  hintText: 'Ceritakan kenapa resep ini enak & hemat',
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Estimasi (Rp)',
                      ),
                      validator: _validateNumber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _minutesController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Menit',
                      ),
                      validator: _validateNumber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _servingsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Porsi',
                      ),
                      validator: _validateNumber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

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
                children: RecipeCategory.values.map((cat) {
                  return ChoiceChip(
                    label: Text('${cat.emoji} ${cat.label}'),
                    selected: _category == cat,
                    onSelected: (_) {
                      setState(() => _category = cat);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              Text(
                'Tingkat Kesulitan',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: ['Mudah', 'Sedang', 'Sulit'].map((level) {
                  return ChoiceChip(
                    label: Text(level),
                    selected: _difficulty == level,
                    onSelected: (_) {
                      setState(() => _difficulty = level);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _ingredientsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Bahan-bahan (satu baris per bahan)',
                  hintText: '1 piring nasi putih\n1 butir telur\n1 sdm kecap',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  final lines = (v ?? '')
                      .split('\n')
                      .where((s) => s.trim().isNotEmpty);

                  if (lines.isEmpty) return 'Isi minimal satu bahan';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _stepsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Langkah Memasak (satu baris per langkah)',
                  hintText: 'Panaskan minyak\nMasukkan telur\nSajikan hangat',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  final lines = (v ?? '')
                      .split('\n')
                      .where((s) => s.trim().isNotEmpty);

                  if (lines.isEmpty) return 'Isi minimal satu langkah';
                  return null;
                },
              ),
              const SizedBox(height: 18),

              Text(
                'Ikon Makanan',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: recipeEmojiOptions.map((emoji) {
                  final selected = _emoji == emoji;

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _emoji = emoji),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? Color(_colorValue).withValues(alpha: 0.2)
                            : (isDark
                                ? AppColors.surfaceDark
                                : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? Color(_colorValue)
                              : (isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              Text(
                'Warna Tema',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 12,
                children: recipeColorOptions.map((c) {
                  final selected = c == _colorValue;

                  return GestureDetector(
                    onTap: () => setState(() => _colorValue = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: isDark
                                    ? Colors.white
                                    : Colors.black87,
                                width: 3,
                              )
                            : null,
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                    _isEditing
                        ? 'Simpan Perubahan'
                        : 'Simpan Resep',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}