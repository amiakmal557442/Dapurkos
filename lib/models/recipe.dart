import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum RecipeCategory {
  nasi('Nasi', '🍚', AppColors.pastelPeach, Color(0xFFC2410C)),
  mie('Mie', '🍜', AppColors.pastelApricot, Color(0xFFEA580C)),
  lauk('Lauk', '🍳', AppColors.pastelButter, Color(0xFFB45309)),
  sayur('Sayur', '🥬', AppColors.pastelMint, Color(0xFF15803D)),
  cemilan('Cemilan', '🍌', AppColors.pastelBerry, Color(0xFFBE185D)),
  minuman('Minuman', '🍋', AppColors.pastelSky, Color(0xFF0369A1));

  const RecipeCategory(
    this.label,
    this.emoji,
    this.pastelColor,
    this.accentColor,
  );

  final String label;
  final String emoji;
  final Color pastelColor;
  final Color accentColor;
}

class Recipe {
  final String id;
  final String name;
  final RecipeCategory category;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final String? imageUrl;
  final String emoji;
  final int prepMinutes;
  final int estimatedCost; // Rupiah
  final int servings;
  final String difficulty;
  final int accentColorValue;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.imageUrl,
    required this.emoji,
    required this.prepMinutes,
    required this.estimatedCost,
    required this.servings,
    required this.difficulty,
    required this.accentColorValue,
  });

  Color get accentColor => Color(accentColorValue);

  String get formattedCost {
    final thousands = (estimatedCost / 1000).round();
    return 'Rp ${thousands}rb';
  }

  String get fullFormattedCost {
    final str = estimatedCost.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buffer.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  Recipe copyWith({
    String? id,
    String? name,
    RecipeCategory? category,
    String? description,
    List<String>? ingredients,
    List<String>? steps,
    String? imageUrl,
    String? emoji,
    int? prepMinutes,
    int? estimatedCost,
    int? servings,
    String? difficulty,
    int? accentColorValue,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      emoji: emoji ?? this.emoji,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
      accentColorValue: accentColorValue ?? this.accentColorValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'description': description,
      'ingredients': ingredients,
      'steps': steps,
      'imageUrl': imageUrl,
      'emoji': emoji,
      'prepMinutes': prepMinutes,
      'estimatedCost': estimatedCost,
      'servings': servings,
      'difficulty': difficulty,
      'accentColorValue': accentColorValue,
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'nasi';
    final category = RecipeCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => RecipeCategory.nasi,
    );

    return Recipe(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: category,
      description: json['description'] as String? ?? '',
      ingredients: List<String>.from(json['ingredients'] as List? ?? const []),
      steps: List<String>.from(json['steps'] as List? ?? const []),
      imageUrl: json['imageUrl'] as String?,
      emoji: json['emoji'] as String? ?? category.emoji,
      prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 15,
      estimatedCost: (json['estimatedCost'] as num?)?.toInt() ?? 10000,
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      difficulty: json['difficulty'] as String? ?? 'Mudah',
      accentColorValue:
          (json['accentColorValue'] as num?)?.toInt() ?? category.accentColor.toARGB32(),
    );
  }
}

class RecipeNote {
  final String recipeId;
  final String content;
  final DateTime updatedAt;

  const RecipeNote({
    required this.recipeId,
    required this.content,
    required this.updatedAt,
  });

  String get formattedDate {
    final d = updatedAt.day.toString().padLeft(2, '0');
    final m = updatedAt.month.toString().padLeft(2, '0');
    final hh = updatedAt.hour.toString().padLeft(2, '0');
    final mm = updatedAt.minute.toString().padLeft(2, '0');
    return '$d/$m • $hh:$mm';
  }
}

const List<String> recipeEmojiOptions = [
  '🍳',
  '🍚',
  '🍜',
  '🥬',
  '🍗',
  '🍲',
  '🍌',
  '🍋',
  '🥚',
  '🍝',
  '🥪',
  '🥗',
];

const List<int> recipeColorOptions = [
  0xFFE85D2A, // Terracotta
  0xFF2E7D5B, // Herb green
  0xFFD97706, // Golden honey
  0xFFC2410C, // Roasted chili
  0xFFBE185D, // Berry
  0xFF0369A1, // Fresh sky
];
