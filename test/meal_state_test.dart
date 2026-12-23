import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dapurkos/database/database_helper.dart';
import 'package:dapurkos/services/meal_api_service.dart';
import 'package:dapurkos/state/meal_state.dart';

class MockMealApiService extends Mock implements MealApiService {}

class MockDatabaseHelper extends Mock implements DatabaseHelper {}

void main() {
  late MealState state;
  late MockMealApiService apiService;
  late MockDatabaseHelper databaseHelper;

  setUp(() {
    apiService = MockMealApiService();
    databaseHelper = MockDatabaseHelper();

    when(() => apiService.dispose()).thenAnswer((_) {});

    state = MealState(
      apiService: apiService,
      databaseHelper: databaseHelper,
    );
  });

  tearDown(() {
    state.dispose();
  });

  group('MealState', () {
    test('Kondisi awal MealState', () {
      expect(state.userId, isNull);
      expect(state.meals, isEmpty);
      expect(state.selectedMeal, isNull);
      expect(state.isLoading, false);
      expect(state.isDetailLoading, false);
      expect(state.isOffline, false);
      expect(state.errorMessage, isNull);
    });

    test('Mengatur user ID', () {
      state.setUserId('user_123');

      expect(state.userId, 'user_123');
      expect(state.meals, isEmpty);
      expect(state.selectedMeal, isNull);
    });

    test('Mengganti akun mereset state', () {
      state.setUserId('user_123');
      state.setUserId('user_456');

      expect(state.userId, 'user_456');
      expect(state.meals, isEmpty);
      expect(state.selectedMeal, isNull);
      expect(state.isLoading, false);
      expect(state.isDetailLoading, false);
      expect(state.isOffline, false);
      expect(state.errorMessage, isNull);
    });

    test('Logout mereset user ID', () {
      state.setUserId('user_123');
      state.setUserId(null);

      expect(state.userId, isNull);
      expect(state.meals, isEmpty);
      expect(state.selectedMeal, isNull);
    });

    test('Search tanpa login tidak memanggil API', () async {
      await state.searchMeals('chicken');

      expect(state.meals, isEmpty);
      expect(state.isLoading, false);

      verifyNever(
        () => apiService.searchMeals(any()),
      );
    });

    test('Search kosong tidak memanggil API', () async {
      state.setUserId('user_123');

      await state.searchMeals('   ');

      expect(state.meals, isEmpty);
      expect(state.isLoading, false);
      expect(state.errorMessage, isNull);

      verifyNever(
        () => apiService.searchMeals(any()),
      );
    });

    test('Search berhasil tanpa hasil', () async {
      state.setUserId('user_123');

      when(
        () => apiService.searchMeals('chicken'),
      ).thenAnswer((_) async => []);

      await state.searchMeals('  chicken  ');

      expect(state.meals, isEmpty);
      expect(state.isLoading, false);
      expect(state.isOffline, false);
      expect(state.errorMessage, isNull);

      verify(
        () => apiService.searchMeals('chicken'),
      ).called(1);
    });

    test('Search offline menggunakan cache', () async {
      state.setUserId('user_123');

      when(
        () => apiService.searchMeals('chicken'),
      ).thenThrow(Exception('No internet'));

      when(
        () => databaseHelper.getCachedMeals(),
      ).thenAnswer((_) async => []);

      await state.searchMeals('chicken');

      expect(state.isOffline, true);
      expect(state.isLoading, false);
      expect(state.meals, isEmpty);
      expect(
        state.errorMessage,
        contains('Tidak ada hasil pencarian tersimpan'),
      );
    });

    test('Search gagal jika API dan cache gagal', () async {
      state.setUserId('user_123');

      when(
        () => apiService.searchMeals('chicken'),
      ).thenThrow(Exception('No internet'));

      when(
        () => databaseHelper.getCachedMeals(),
      ).thenThrow(Exception('Database error'));

      await state.searchMeals('chicken');

      expect(state.meals, isEmpty);
      expect(state.isLoading, false);
      expect(
        state.errorMessage,
        'Gagal mengambil data resep.',
      );
    });

    test('Detail tanpa login tidak memanggil API', () async {
      await state.getMealDetail('123');

      expect(state.selectedMeal, isNull);
      expect(state.isDetailLoading, false);

      verifyNever(
        () => apiService.getMealDetail(any()),
      );
    });

    test('Detail tidak tersedia di API dan cache', () async {
      state.setUserId('user_123');

      when(
        () => apiService.getMealDetail('123'),
      ).thenAnswer((_) async => null);

      when(
        () => databaseHelper.getCachedMealDetail('123'),
      ).thenAnswer((_) async => null);

      await state.getMealDetail('123');

      expect(state.selectedMeal, isNull);
      expect(state.isDetailLoading, false);
      expect(
        state.errorMessage,
        contains('Detail resep tidak tersedia'),
      );
    });

    test('Detail gagal jika API dan cache gagal', () async {
      state.setUserId('user_123');

      when(
        () => apiService.getMealDetail('123'),
      ).thenThrow(Exception('No internet'));

      when(
        () => databaseHelper.getCachedMealDetail('123'),
      ).thenThrow(Exception('Database error'));

      await state.getMealDetail('123');

      expect(state.selectedMeal, isNull);
      expect(state.isDetailLoading, false);
      expect(
        state.errorMessage,
        'Gagal mengambil detail resep.',
      );
    });

    test('Clear search mereset pencarian', () {
      state.clearSearch();

      expect(state.meals, isEmpty);
      expect(state.isLoading, false);
      expect(state.isOffline, false);
      expect(state.errorMessage, isNull);
    });

    test('Clear selected meal mereset detail', () {
      state.clearSelectedMeal();

      expect(state.selectedMeal, isNull);
      expect(state.isDetailLoading, false);
      expect(state.isOffline, false);
      expect(state.errorMessage, isNull);
    });

    test('Dispose menutup API service', () {
      final otherApi = MockMealApiService();

      when(() => otherApi.dispose()).thenAnswer((_) {});

      final otherState = MealState(
        apiService: otherApi,
        databaseHelper: databaseHelper,
      );

      otherState.dispose();

      verify(() => otherApi.dispose()).called(1);
    });
  });
}