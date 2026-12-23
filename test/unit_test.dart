import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dapurkos/state/recipe_state.dart';
import 'package:dapurkos/database/database_helper.dart';
import 'package:dapurkos/models/recipe.dart';

class MockDatabaseHelper extends Mock
    implements DatabaseHelper {}

class FakeRecipe extends Fake implements Recipe {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecipeState state;
  late MockDatabaseHelper db;

  setUpAll(() {
    registerFallbackValue(FakeRecipe());
  });

  setUp(() async {
    db = MockDatabaseHelper();

    when(() => db.getRecipes())
        .thenAnswer((_) async => <Recipe>[]);

    when(() => db.insertRecipe(any()))
        .thenAnswer((_) async => 1);

    state = RecipeState(
      firestore: FakeFirebaseFirestore(),
      db: db,
    );

    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() {
    state.dispose();
  });

  group('RecipeState', () {
    test('Memuat resep awal', () {
      expect(state.isLoading, false);
      expect(state.recipes.length, 8);
    });

    test('User awal belum login', () {
      expect(state.userId, isNull);
    });

    test('Favorit awal kosong', () {
      expect(state.favoriteCount, 0);
      expect(state.favoriteIds, isEmpty);
    });

    test('Catatan awal kosong', () {
      expect(state.notesCount, 0);
    });

    test('Mencari resep berdasarkan ID', () {
      final recipe = state.getRecipeById('r_nasgor');

      expect(recipe, isNotNull);
      expect(recipe!.name, 'Nasi Goreng Telur Kecap');
    });

    test('ID resep tidak ditemukan', () {
      expect(
        state.getRecipeById('tidak_ada'),
        isNull,
      );
    });

    test('Filter kategori nasi', () {
      state.setSelectedCategory(RecipeCategory.nasi);

      expect(state.filteredRecipes.length, 1);
      expect(state.filteredRecipes.first.id, 'r_nasgor');
    });

    test('Pencarian resep mie', () {
      state.setSearchQuery('mie');

      expect(state.filteredRecipes.length, 1);
      expect(state.filteredRecipes.first.id, 'r_mie');
    });

    test('Filter berdasarkan budget', () {
      state.setMaxBudget(9000);

      expect(state.filteredRecipes, isNotEmpty);

      expect(
        state.filteredRecipes.every(
          (recipe) => recipe.estimatedCost <= 9000,
        ),
        true,
      );
    });

    test('Reset filter', () {
      state.setSelectedCategory(RecipeCategory.nasi);
      state.setSearchQuery('mie');
      state.setMaxBudget(10000);

      state.resetFilters();

      expect(state.selectedCategory, isNull);
      expect(state.searchQuery, isEmpty);
      expect(state.maxBudget, isNull);
      expect(state.filteredRecipes.length, 8);
    });

    test('Mengubah tab aktif', () {
      state.setActiveTab(2);

      expect(state.activeTabIndex, 2);
    });

    test('Resep bawaan tidak dapat diedit', () {
      expect(state.canEditRecipe('r_nasgor'), false);
    });
  });
}