import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_image.dart';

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
  final _picker = ImagePicker();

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
  String? _imageUrl;
  bool _isPickingImage = false;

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
    _imageUrl = e?.imageUrl;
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

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 78,
      );

      if (picked == null) return;

      String savedPath = picked.path;

      // Copy into app documents directory so image persists across restarts/closing.
      if (!kIsWeb) {
        final docsDir = await getApplicationDocumentsDirectory();
        final imagesDir = Directory(p.join(docsDir.path, 'recipe_images'));
        if (!imagesDir.existsSync()) {
          await imagesDir.create(recursive: true);
        }

        final ext = p.extension(picked.path).isNotEmpty
            ? p.extension(picked.path)
            : '.jpg';
        final fileName = 'recipe_${DateTime.now().microsecondsSinceEpoch}$ext';
        final targetPath = p.join(imagesDir.path, fileName);
        final copied = await File(picked.path).copy(targetPath);
        savedPath = copied.path;
      }

      if (!mounted) return;
      setState(() => _imageUrl = savedPath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil gambar: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _enterImageUrl() async {
    final controller = TextEditingController(
      text: (_imageUrl != null && _imageUrl!.startsWith('http'))
          ? _imageUrl!
          : '',
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('URL Gambar Makanan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://contoh.com/foto-makanan.jpg',
            prefixIcon: Icon(Icons.link_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 42),
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Pakai'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (result == null || result.isEmpty) return;

    if (!result.startsWith('http://') && !result.startsWith('https://')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL harus diawali http:// atau https://'),
        ),
      );
      return;
    }

    setState(() => _imageUrl = result);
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
      imageUrl: _imageUrl,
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
    final hasImage = _imageUrl != null && _imageUrl!.trim().isNotEmpty;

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
                    RecipeImage(
                      imageUrl: _imageUrl,
                      fallbackEmoji: _emoji,
                      fallbackBg:
                          isDark ? AppColors.surfaceDark : Colors.white,
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(14),
                      emojiSize: 28,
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
              const SizedBox(height: 18),

              // =====================================
              // TAMBAHKAN GAMBAR (right below Kategori)
              // =====================================
              Text(
                'Tambahkan Gambar',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  children: [
                    if (hasImage) ...[
                      Stack(
                        children: [
                          RecipeImage(
                            imageUrl: _imageUrl,
                            fallbackEmoji: _emoji,
                            fallbackBg: isDark
                                ? AppColors.surfaceDarkElevated
                                : AppColors.pastelPeach,
                            width: double.infinity,
                            height: 168,
                            borderRadius: BorderRadius.circular(14),
                            emojiSize: 44,
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: InkWell(
                              onTap: () => setState(() => _imageUrl = null),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        height: 112,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceDarkElevated
                              : AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 34,
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pilih foto makanan dari galeri, kamera, atau URL',
                              textAlign: TextAlign.center,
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
                      const SizedBox(height: 12),
                    ],
                    if (_isPickingImage)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: LinearProgressIndicator(),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 18,
                            ),
                            label: const Text('Galeri'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(
                              Icons.photo_camera_outlined,
                              size: 18,
                            ),
                            label: const Text('Kamera'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                            ),
                            onPressed: _enterImageUrl,
                            icon: const Icon(Icons.link_rounded, size: 18),
                            label: const Text('URL'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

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
                'Ikon Makanan (Cadangan)',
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
