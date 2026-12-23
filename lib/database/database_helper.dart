import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/recipe.dart';
import '../models/meal.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dapurkos.db');

    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createCachedMealsTable(db);
        }
      },
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        ingredients TEXT NOT NULL,
        steps TEXT NOT NULL,
        image_url TEXT,
        emoji TEXT NOT NULL,
        prep_minutes INTEGER NOT NULL,
        estimated_cost INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        difficulty TEXT NOT NULL,
        accent_color_value INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        recipe_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (recipe_id)
          REFERENCES recipes(id)
          ON DELETE CASCADE,
        UNIQUE (user_id, recipe_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE recipe_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        recipe_id TEXT NOT NULL,
        content TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (recipe_id)
          REFERENCES recipes(id)
          ON DELETE CASCADE,
        UNIQUE (user_id, recipe_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE recent_searches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        keyword TEXT NOT NULL,
        searched_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_favorites_user
      ON favorites(user_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_recipe_notes_user
      ON recipe_notes(user_id)
    ''');

    await _createCachedMealsTable(db);
  }

  Future<void> _createCachedMealsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE cached_meals (
        id TEXT PRIMARY KEY,
        data_json TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
  }

  // =========================
  // RECIPE
  // =========================

  Future<int> insertRecipe(Recipe recipe) async {
    final db = await database;

    final existing = await db.query(
      'recipes',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [recipe.id],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      return db.update(
        'recipes',
        _recipeToMap(recipe),
        where: 'id = ?',
        whereArgs: [recipe.id],
      );
    }

    return db.insert('recipes', _recipeToMap(recipe));
  }

  Future<List<Recipe>> getRecipes() async {
    final db = await database;

    final result = await db.query(
      'recipes',
      orderBy: 'name ASC',
    );

    return result.map(_mapToRecipe).toList();
  }

  Future<Recipe?> getRecipeById(String id) async {
    final db = await database;

    final result = await db.query(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return _mapToRecipe(result.first);
  }

  Future<int> updateRecipe(Recipe recipe) async {
    final db = await database;

    return db.update(
      'recipes',
      _recipeToMap(recipe),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  Future<int> deleteRecipe(String id) async {
    final db = await database;

    return db.delete(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Map<String, dynamic> _recipeToMap(Recipe recipe) {
    return {
      'id': recipe.id,
      'name': recipe.name,
      'category': recipe.category.name,
      'description': recipe.description,
      'ingredients': jsonEncode(recipe.ingredients),
      'steps': jsonEncode(recipe.steps),
      'image_url': recipe.imageUrl,
      'emoji': recipe.emoji,
      'prep_minutes': recipe.prepMinutes,
      'estimated_cost': recipe.estimatedCost,
      'servings': recipe.servings,
      'difficulty': recipe.difficulty,
      'accent_color_value': recipe.accentColorValue,
    };
  }

  Recipe _mapToRecipe(Map<String, dynamic> map) {
    return Recipe(
      id: map['id'] as String,
      name: map['name'] as String,
      category: RecipeCategory.values.firstWhere(
        (category) => category.name == map['category'],
        orElse: () => RecipeCategory.nasi,
      ),
      description: map['description'] as String,
      ingredients: List<String>.from(
        jsonDecode(map['ingredients'] as String),
      ),
      steps: List<String>.from(
        jsonDecode(map['steps'] as String),
      ),
      imageUrl: map['image_url'] as String?,
      emoji: map['emoji'] as String,
      prepMinutes: map['prep_minutes'] as int,
      estimatedCost: map['estimated_cost'] as int,
      servings: map['servings'] as int,
      difficulty: map['difficulty'] as String,
      accentColorValue: map['accent_color_value'] as int,
    );
  }

  // =========================
  // FAVORITES
  // =========================

  Future<int> insertFavorite(
    String userId,
    String recipeId,
  ) async {
    final db = await database;

    return db.insert(
      'favorites',
      {
        'user_id': userId,
        'recipe_id': recipeId,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Recipe>> getFavorites(String userId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT recipes.*
      FROM recipes
      INNER JOIN favorites
        ON recipes.id = favorites.recipe_id
      WHERE favorites.user_id = ?
      ORDER BY favorites.created_at DESC
      ''',
      [userId],
    );

    return result.map(_mapToRecipe).toList();
  }

  Future<bool> isFavorite(
    String userId,
    String recipeId,
  ) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<int> deleteFavorite(
    String userId,
    String recipeId,
  ) async {
    final db = await database;

    return db.delete(
      'favorites',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
    );
  }

  // =========================
  // RECIPE NOTES
  // =========================

  Future<void> saveNote(
    String userId,
    String recipeId,
    String content,
  ) async {
    final db = await database;
    final trimmed = content.trim();

    if (trimmed.isEmpty) {
      await deleteNote(userId, recipeId);
      return;
    }

    final existing = await db.query(
      'recipe_notes',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
      limit: 1,
    );

    final data = {
      'user_id': userId,
      'recipe_id': recipeId,
      'content': trimmed,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (existing.isNotEmpty) {
      await db.update(
        'recipe_notes',
        data,
        where: 'user_id = ? AND recipe_id = ?',
        whereArgs: [userId, recipeId],
      );
    } else {
      await db.insert(
        'recipe_notes',
        data,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<RecipeNote?> getNote(
    String userId,
    String recipeId,
  ) async {
    final db = await database;

    final result = await db.query(
      'recipe_notes',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    final map = result.first;

    return RecipeNote(
      recipeId: map['recipe_id'] as String,
      content: map['content'] as String,
      updatedAt: DateTime.parse(
        map['updated_at'] as String,
      ),
    );
  }

  Future<int> deleteNote(
    String userId,
    String recipeId,
  ) async {
    final db = await database;

    return db.delete(
      'recipe_notes',
      where: 'user_id = ? AND recipe_id = ?',
      whereArgs: [userId, recipeId],
    );
  }

  // =========================
  // SYNC USER DATA
  // =========================

  Future<void> syncUserFavorites(
    String userId,
    Set<String> recipeIds,
  ) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'favorites',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      for (final recipeId in recipeIds) {
        await txn.insert(
          'favorites',
          {
            'user_id': userId,
            'recipe_id': recipeId,
            'created_at': DateTime.now().toIso8601String(),
          },
        );
      }
    });
  }

  Future<void> syncUserNotes(
    String userId,
    Map<String, RecipeNote> notes,
  ) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'recipe_notes',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      for (final note in notes.values) {
        await txn.insert(
          'recipe_notes',
          {
            'user_id': userId,
            'recipe_id': note.recipeId,
            'content': note.content,
            'updated_at': note.updatedAt.toIso8601String(),
          },
        );
      }
    });
  }

  // =========================
  // RECENT SEARCHES
  // =========================

  Future<void> addRecentSearch(String keyword) async {
    final db = await database;
    final cleaned = keyword.trim();

    if (cleaned.isEmpty) return;

    await db.transaction((txn) async {
      await txn.delete(
        'recent_searches',
        where: 'LOWER(keyword) = LOWER(?)',
        whereArgs: [cleaned],
      );

      await txn.insert(
        'recent_searches',
        {
          'keyword': cleaned,
          'searched_at': DateTime.now().toIso8601String(),
        },
      );

      await txn.execute('''
        DELETE FROM recent_searches
        WHERE id NOT IN (
          SELECT id FROM recent_searches
          ORDER BY searched_at DESC
          LIMIT 8
        )
      ''');
    });
  }

  Future<List<String>> getRecentSearches() async {
    final db = await database;

    final result = await db.query(
      'recent_searches',
      columns: ['keyword'],
      orderBy: 'searched_at DESC',
      limit: 8,
    );

    return result
        .map((row) => row['keyword'] as String)
        .toList();
  }

  Future<int> deleteRecentSearch(String keyword) async {
    final db = await database;

    return db.delete(
      'recent_searches',
      where: 'keyword = ?',
      whereArgs: [keyword],
    );
  }

  Future<int> clearRecentSearches() async {
    final db = await database;
    return db.delete('recent_searches');
  }

  // =========================
  // THEMEALDB CACHE
  // =========================

  Future<void> saveCachedMeals(List<Meal> meals) async {
    final db = await database;

    await db.transaction((txn) async {
      for (final meal in meals) {
        await txn.insert(
          'cached_meals',
          {
            'id': meal.id,
            'data_json': jsonEncode(meal.toJson()),
            'cached_at': DateTime.now().toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Meal>> getCachedMeals() async {
    final db = await database;

    final result = await db.query(
      'cached_meals',
      orderBy: 'cached_at DESC',
    );

    return result.map((row) {
      final json = jsonDecode(
        row['data_json'] as String,
      ) as Map<String, dynamic>;

      return Meal.fromJson(json);
    }).toList();
  }

  Future<void> saveCachedMealDetail(Meal meal) async {
    final db = await database;

    await db.insert(
      'cached_meals',
      {
        'id': meal.id,
        'data_json': jsonEncode(meal.toJson()),
        'cached_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Meal?> getCachedMealDetail(String mealId) async {
    final db = await database;

    final result = await db.query(
      'cached_meals',
      where: 'id = ?',
      whereArgs: [mealId],
      limit: 1,
    );

    if (result.isEmpty) return null;

    final json = jsonDecode(
      result.first['data_json'] as String,
    ) as Map<String, dynamic>;

    return Meal.fromJson(json);
  }

  // =========================
  // CLOSE DATABASE
  // =========================

  Future<void> close() async {
    if (_database == null) return;

    await _database!.close();
    _database = null;
  }
}