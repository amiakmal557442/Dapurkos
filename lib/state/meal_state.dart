import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';

class MealState extends ChangeNotifier {
  MealState({
    MealApiService? apiService,
    DatabaseHelper? databaseHelper,
  })  : _apiService = apiService ?? MealApiService(),
        _databaseHelper =
            databaseHelper ?? DatabaseHelper.instance;

  final MealApiService _apiService;
  final DatabaseHelper _databaseHelper;

  String? _userId;

  List<Meal> _meals = [];
  Meal? _selectedMeal;

  bool _isLoading = false;
  bool _isDetailLoading = false;
  bool _isOffline = false;

  String? _errorMessage;

  int _searchRequestId = 0;
  int _detailRequestId = 0;

  // =========================
  // GETTERS
  // =========================

  String? get userId => _userId;

  List<Meal> get meals => List.unmodifiable(_meals);

  Meal? get selectedMeal => _selectedMeal;

  bool get isLoading => _isLoading;
  bool get isDetailLoading => _isDetailLoading;
  bool get isOffline => _isOffline;

  String? get errorMessage => _errorMessage;

  // =========================
  // USER ACCOUNT
  // =========================

  void setUserId(String? id) {
    if (_userId == id) return;

    _userId = id;

    // Batalkan respons request akun sebelumnya.
    _searchRequestId++;
    _detailRequestId++;

    // Reset seluruh state ketika akun berganti.
    _meals = [];
    _selectedMeal = null;

    _isLoading = false;
    _isDetailLoading = false;
    _isOffline = false;

    _errorMessage = null;

    notifyListeners();
  }

  // =========================
  // SEARCH MEALS
  // =========================

  Future<void> searchMeals(String keyword) async {
    final uid = _userId;
    final cleanedKeyword = keyword.trim();

    if (uid == null || cleanedKeyword.isEmpty) {
      clearSearch();
      return;
    }

    final requestId = ++_searchRequestId;

    _isLoading = true;
    _errorMessage = null;
    _isOffline = false;
    _meals = [];

    notifyListeners();

    try {
      final result = await _apiService.searchMeals(
        cleanedKeyword,
      );

      if (requestId != _searchRequestId ||
          _userId != uid) {
        return;
      }

      final foundMeals = result
          .map((json) => Meal.fromJson(json))
          .toList();

      _meals = foundMeals;
      _isOffline = false;

      if (foundMeals.isNotEmpty) {
        try {
          await _databaseHelper.saveCachedMeals(
            foundMeals,
          );
        } catch (e) {
          debugPrint('Gagal menyimpan cache resep: $e');
        }
      }
    } catch (e) {
      if (requestId != _searchRequestId ||
          _userId != uid) {
        return;
      }

      try {
        final cachedMeals =
            await _databaseHelper.getCachedMeals();

        if (requestId != _searchRequestId ||
            _userId != uid) {
          return;
        }

        final keywordLower =
            cleanedKeyword.toLowerCase();

        _meals = cachedMeals.where((meal) {
          return meal.name
                  .toLowerCase()
                  .contains(keywordLower) ||
              meal.category
                  .toLowerCase()
                  .contains(keywordLower) ||
              meal.area
                  .toLowerCase()
                  .contains(keywordLower);
        }).toList();

        _isOffline = true;

        if (_meals.isEmpty) {
          _errorMessage =
              'Tidak ada hasil pencarian tersimpan. '
              'Hubungkan internet untuk mencari resep.';
        }
      } catch (e) {
        if (requestId != _searchRequestId ||
            _userId != uid) {
          return;
        }

        _meals = [];
        _errorMessage = 'Gagal mengambil data resep.';
      }
    } finally {
      if (requestId == _searchRequestId &&
          _userId == uid) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // =========================
  // MEAL DETAIL
  // =========================

  Future<void> getMealDetail(String mealId) async {
    final uid = _userId;

    if (uid == null) return;

    final requestId = ++_detailRequestId;

    _isDetailLoading = true;
    _selectedMeal = null;
    _errorMessage = null;
    _isOffline = false;

    notifyListeners();

    try {
      final result = await _apiService.getMealDetail(
        mealId,
      );

      if (requestId != _detailRequestId ||
          _userId != uid) {
        return;
      }

      if (result == null) {
        throw Exception('Detail resep tidak ditemukan.');
      }

      final meal = Meal.fromJson(result);

      _selectedMeal = meal;

      try {
        await _databaseHelper.saveCachedMealDetail(
          meal,
        );
      } catch (e) {
        debugPrint('Gagal menyimpan cache detail: $e');
      }
    } catch (e) {
      if (requestId != _detailRequestId ||
          _userId != uid) {
        return;
      }

      try {
        final cachedMeal =
            await _databaseHelper.getCachedMealDetail(
          mealId,
        );

        if (requestId != _detailRequestId ||
            _userId != uid) {
          return;
        }

        if (cachedMeal != null) {
          _selectedMeal = cachedMeal;
          _isOffline = true;
        } else {
          _errorMessage =
              'Detail resep tidak tersedia. '
              'Periksa koneksi internet.';
        }
      } catch (e) {
        if (requestId != _detailRequestId ||
            _userId != uid) {
          return;
        }

        _errorMessage = 'Gagal mengambil detail resep.';
      }
    } finally {
      if (requestId == _detailRequestId &&
          _userId == uid) {
        _isDetailLoading = false;
        notifyListeners();
      }
    }
  }

  // =========================
  // CLEAR SEARCH
  // =========================

  void clearSearch() {
    _searchRequestId++;

    _meals = [];
    _isLoading = false;
    _errorMessage = null;
    _isOffline = false;

    notifyListeners();
  }

  // =========================
  // CLEAR SELECTED MEAL
  // =========================

  void clearSelectedMeal() {
    _detailRequestId++;

    _selectedMeal = null;
    _isDetailLoading = false;
    _errorMessage = null;
    _isOffline = false;

    notifyListeners();
  }

  @override
  void dispose() {
    _searchRequestId++;
    _detailRequestId++;

    _apiService.dispose();

    super.dispose();
  }
}