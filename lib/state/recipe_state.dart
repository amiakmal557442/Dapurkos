import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe.dart';
import '../database/database_helper.dart';
import '../services/recipe_api_service.dart';

class RecipeState extends ChangeNotifier {
  RecipeState({
    FirebaseFirestore? firestore,
    DatabaseHelper? db,
    RecipeApiService? recipeApi,
    bool initializeDatabase = true,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _db = db ?? DatabaseHelper.instance,
        _recipeApi = recipeApi ?? RecipeApiService() {
    _seedInitialRecipes();

    if (initializeDatabase) {
      initialize();
    } else {
      _isLoading = false;
    }
  }

  final DatabaseHelper _db;
  final FirebaseFirestore _firestore;
  final RecipeApiService _recipeApi;

  String? _userId;
  bool _isLoading = true;
  int _loadVersion = 0;

  bool get isLoading => _isLoading;
  String? get userId => _userId;

  final List<Recipe> _recipes = [];
  final List<Recipe> _seedRecipes = [];

  final Set<String> _favoriteIds = {};
  final Map<String, RecipeNote> _notes = {};
  final List<String> _recentSearches = [];

  RecipeCategory? _selectedCategory;
  String _searchQuery = '';
  int? _maxBudget;
  int _activeTabIndex = 0;

  // =========================
  // FIRESTORE HELPERS
  // =========================

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String name,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection(name);
  }

  bool _isCurrent(String uid, int version) {
    return _userId == uid && _loadVersion == version;
  }

  bool _ownsRecipe(String uid, String recipeId) {
    if (_userId != uid) return false;

    final recipe = getRecipeById(recipeId);

    if (recipe == null) return false;

    final isSeed = _seedRecipes.any(
      (r) => r.id == recipeId,
    );

    return !isSeed;
  }

  bool canEditRecipe(String recipeId) {
    final uid = _userId;

    if (uid == null) return false;

    return _ownsRecipe(uid, recipeId);
  }

  // =========================
  // DATABASE INITIALIZATION
  // =========================

  Future<void> initialize() async {
    try {
      _seedRecipes
        ..clear()
        ..addAll(_recipes);

      final savedRecipes = await _db.getRecipes();
      final seedIds = _seedRecipes.map((r) => r.id).toSet();

      // Always upsert seed recipes so updated internet image URLs persist in SQLite.
      for (final recipe in _seedRecipes) {
        await _db.insertRecipe(recipe);
      }

      final cachedCustomRecipes = savedRecipes
          .where((r) => !seedIds.contains(r.id))
          .toList();

      _recipes
        ..clear()
        ..addAll(cachedCustomRecipes)
        ..addAll(_seedRecipes);

      _isLoading = false;

      notifyListeners();

      final uid = _userId;

      if (uid != null) {
        await _loadUserData(uid, _loadVersion);
      }
    } catch (e) {
      _isLoading = false;

      debugPrint('Gagal memuat database: $e');

      notifyListeners();
    }
  }

  // =========================
  // USER DATA
  // =========================

  void setUserId(String? id) {
    debugPrint('=== SET USER ID ===');
    debugPrint('UID baru: $id');
    debugPrint('UID lama: $_userId');
    debugPrint('Database loading: $_isLoading');

    if (_userId == id) return;

    _userId = id;
    _loadVersion++;

    _favoriteIds.clear();
    _notes.clear();
    _recentSearches.clear();

    _recipes
      ..clear()
      ..addAll(_seedRecipes);

    _selectedCategory = null;
    _searchQuery = '';
    _maxBudget = null;
    _activeTabIndex = 0;

    notifyListeners();

    if (id != null && !_isLoading) {
      _loadUserData(id, _loadVersion);
    }
  }

  // =========================
  // GET DATA PER AKUN
  // =========================

  Future<void> _loadUserData(
    String uid,
    int version,
  ) async {
    debugPrint('=== LOAD USER DATA ===');
    debugPrint('UID: $uid');

    try {
      final cloudRecipes = await _recipeApi.getRecipes(uid);
      debugPrint('Jumlah resep cloud: ${cloudRecipes.length}');

      if (!_isCurrent(uid, version)) return;

      final availableIds = <String>{
        ..._seedRecipes.map((r) => r.id),
        ...cloudRecipes.map((r) => r.id),
      };

      final favorites = await _collection(
        uid,
        'favorites',
      ).get();

      debugPrint('Jumlah dokumen favorit: ${favorites.docs.length}');
      debugPrint('ID favorit Firestore: ${favorites.docs.map((doc) => doc.id).toList()}');

      final notes = await _collection(
        uid,
        'notes',
      ).get();

      final searches = await _collection(
        uid,
        'recent_searches',
      )
          .orderBy('updatedAt', descending: true)
          .limit(8)
          .get();

      if (!_isCurrent(uid, version)) return;

      final loadedFavorites = favorites.docs
          .map((doc) => doc.id)
          .where(availableIds.contains)
          .toSet();

      debugPrint('Jumlah ID resep tersedia: ${availableIds.length}');
      debugPrint('Favorit setelah filter: $loadedFavorites');
      debugPrint('Favorit tidak cocok: ${favorites.docs.map((doc) => doc.id).where((id) => !availableIds.contains(id)).toList()}');

      final loadedNotes = <String, RecipeNote>{};

      for (final doc in notes.docs) {
        if (!availableIds.contains(doc.id)) continue;

        final data = doc.data();
        final timestamp = data['updatedAt'];

        loadedNotes[doc.id] = RecipeNote(
          recipeId: doc.id,
          content: data['content'] as String? ?? '',
          updatedAt: timestamp is Timestamp
              ? timestamp.toDate()
              : DateTime.now(),
        );
      }

      final loadedSearches = searches.docs
          .map((doc) => doc.data()['term'] as String? ?? '')
          .where((term) => term.isNotEmpty)
          .toList();

      for (final recipe in cloudRecipes) {
        await _db.insertRecipe(recipe);
      }

      if (!_isCurrent(uid, version)) return;

      await _db.syncUserFavorites(uid, loadedFavorites);

      if (!_isCurrent(uid, version)) return;

      await _db.syncUserNotes(uid, loadedNotes);

      if (!_isCurrent(uid, version)) return;

      _recipes
        ..clear()
        ..addAll(cloudRecipes)
        ..addAll(_seedRecipes);

      _favoriteIds
        ..clear()
        ..addAll(loadedFavorites);

      _notes
        ..clear()
        ..addAll(loadedNotes);

      _recentSearches
        ..clear()
        ..addAll(loadedSearches);

      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('GAGAL LOAD USER DATA: $e');
      debugPrintStack(stackTrace: stackTrace);
      debugPrint('Gagal memuat data pengguna dari cloud, fallback lokal: $e');

      try {
        final localRecipes = await _db.getRecipes();
        final seedIds = _seedRecipes.map((r) => r.id).toSet();
        final customRecipes = localRecipes
            .where((r) => !seedIds.contains(r.id))
            .toList();
        final localFavorites = await _db.getFavorites(uid);

        if (!_isCurrent(uid, version)) return;

        _recipes
          ..clear()
          ..addAll(customRecipes)
          ..addAll(_seedRecipes);

        _favoriteIds
          ..clear()
          ..addAll(localFavorites.map((r) => r.id));

        notifyListeners();
      } catch (localError) {
        debugPrint('Gagal memuat fallback lokal: $localError');
      }
    }
  }

  // =========================
  // GETTERS
  // =========================

  List<Recipe> get recipes =>
      List.unmodifiable(_recipes);

  Set<String> get favoriteIds =>
      Set.unmodifiable(_favoriteIds);

  List<String> get recentSearches =>
      List.unmodifiable(_recentSearches);

  RecipeCategory? get selectedCategory =>
      _selectedCategory;

  String get searchQuery => _searchQuery;

  int? get maxBudget => _maxBudget;

  int get activeTabIndex => _activeTabIndex;

  int get favoriteCount => _favoriteIds.length;

  int get notesCount => _notes.length;

  List<Recipe> get favoriteRecipes => _recipes
      .where(
        (recipe) => _favoriteIds.contains(recipe.id),
      )
      .toList();

  List<Recipe> get notedRecipes => _recipes
      .where(
        (recipe) => _notes.containsKey(recipe.id),
      )
      .toList();

  List<Recipe> get budgetRecipes => _recipes
      .where(
        (recipe) => recipe.estimatedCost <= 12000,
      )
      .toList();

  List<Recipe> get filteredRecipes {
    final q = _searchQuery.trim().toLowerCase();

    return _recipes.where((recipe) {
      final matchesCategory = _selectedCategory == null ||
          recipe.category == _selectedCategory;

      final matchesBudget = _maxBudget == null ||
          recipe.estimatedCost <= _maxBudget!;

      final matchesQuery = q.isEmpty ||
          recipe.name.toLowerCase().contains(q) ||
          recipe.category.label.toLowerCase().contains(q) ||
          recipe.ingredients.any(
            (ingredient) =>
                ingredient.toLowerCase().contains(q),
          );

      return matchesCategory &&
          matchesBudget &&
          matchesQuery;
    }).toList();
  }

  Recipe? getRecipeById(String id) {
    final index = _recipes.indexWhere(
      (r) => r.id == id,
    );

    if (index == -1) return null;

    return _recipes[index];
  }

  bool isFavorite(String recipeId) =>
      _favoriteIds.contains(recipeId);

  RecipeNote? getNote(String recipeId) =>
      _notes[recipeId];

  // =========================
  // FILTERS
  // =========================

  void setActiveTab(int index) {
    if (index == _activeTabIndex) return;

    _activeTabIndex = index;

    notifyListeners();
  }

  void setSelectedCategory(RecipeCategory? category) {
    if (_selectedCategory == category) return;

    _selectedCategory = category;

    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;

    _searchQuery = query;

    notifyListeners();
  }

  void setMaxBudget(int? budget) {
    if (_maxBudget == budget) return;

    _maxBudget = budget;

    notifyListeners();
  }

  void resetFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    _maxBudget = null;

    notifyListeners();
  }

  // =========================
  // RECENT SEARCHES PER ACCOUNT
  // =========================

  String _searchDocId(String term) {
    return Uri.encodeComponent(
      term.trim().toLowerCase(),
    );
  }

  Future<void> addRecentSearch(String term) async {
    final uid = _userId;
    final version = _loadVersion;
    final cleaned = term.trim();

    if (uid == null || cleaned.isEmpty) return;

    try {
      final collection = _collection(
        uid,
        'recent_searches',
      );

      await collection.doc(_searchDocId(cleaned)).set({
        'term': cleaned,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!_isCurrent(uid, version)) return;

      _recentSearches.removeWhere(
        (item) =>
            item.toLowerCase() == cleaned.toLowerCase(),
      );

      _recentSearches.insert(0, cleaned);

      if (_recentSearches.length > 8) {
        final removed = _recentSearches.sublist(8);

        _recentSearches.removeRange(
          8,
          _recentSearches.length,
        );

        final batch = _firestore.batch();

        for (final item in removed) {
          batch.delete(
            collection.doc(_searchDocId(item)),
          );
        }

        await batch.commit();
      }

      if (!_isCurrent(uid, version)) return;

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menyimpan riwayat pencarian: $e');
    }
  }

  Future<void> removeRecentSearch(String term) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null) return;

    try {
      await _collection(uid, 'recent_searches')
          .doc(_searchDocId(term))
          .delete();

      if (!_isCurrent(uid, version)) return;

      _recentSearches.removeWhere(
        (item) =>
            item.toLowerCase() == term.trim().toLowerCase(),
      );

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menghapus riwayat pencarian: $e');
    }
  }

  Future<void> clearRecentSearches() async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null) return;

    try {
      final snapshot = await _collection(
        uid,
        'recent_searches',
      ).get();

      final batch = _firestore.batch();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      if (!_isCurrent(uid, version)) return;

      _recentSearches.clear();

      notifyListeners();
    } catch (e) {
      debugPrint(
        'Gagal menghapus semua riwayat pencarian: $e',
      );
    }
  }

  // =========================
  // FAVORITES
  // =========================

  Future<void> toggleFavorite(String recipeId) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null) return;

    final recipe = getRecipeById(recipeId);

    if (recipe == null) return;

    final wasFavorite = _favoriteIds.contains(recipeId);

    try {
      final ref = _collection(
        uid,
        'favorites',
      ).doc(recipeId);

      if (wasFavorite) {
        await ref.delete();

        await _db.deleteFavorite(uid, recipeId);
      } else {
        await _db.insertRecipe(recipe);

        await ref.set({
          'recipeId': recipeId,
          'createdAt': FieldValue.serverTimestamp(),
        });

        await _db.insertFavorite(uid, recipeId);
      }

      if (!_isCurrent(uid, version)) return;

      if (wasFavorite) {
        _favoriteIds.remove(recipeId);
      } else {
        _favoriteIds.add(recipeId);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memperbarui favorit: $e');

      rethrow;
    }
  }

  // =========================
  // RECIPE NOTES
  // =========================

  Future<void> saveNote(
    String recipeId,
    String content,
  ) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null) return;

    final recipe = getRecipeById(recipeId);

    if (recipe == null) return;

    final trimmed = content.trim();

    if (trimmed.isEmpty) {
      await deleteNote(recipeId);
      return;
    }

    final note = RecipeNote(
      recipeId: recipeId,
      content: trimmed,
      updatedAt: DateTime.now(),
    );

    try {
      await _db.insertRecipe(recipe);

      await _collection(uid, 'notes').doc(recipeId).set({
        'recipeId': recipeId,
        'content': trimmed,
        'updatedAt': Timestamp.fromDate(note.updatedAt),
      });

      await _db.saveNote(
        uid,
        recipeId,
        trimmed,
      );

      if (!_isCurrent(uid, version)) return;

      _notes[recipeId] = note;

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menyimpan catatan: $e');

      rethrow;
    }
  }

  Future<void> deleteNote(String recipeId) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null) return;

    try {
      await _collection(
        uid,
        'notes',
      ).doc(recipeId).delete();

      await _db.deleteNote(uid, recipeId);

      if (!_isCurrent(uid, version)) return;

      _notes.remove(recipeId);

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menghapus catatan: $e');

      rethrow;
    }
  }

  // =========================
  // TAMBAH RESEP
  // =========================

  Future<void> addRecipe(Recipe recipe) async {
    final uid = _userId;
    final version = _loadVersion;
    final user = FirebaseAuth.instance.currentUser;

    if (uid == null || user == null || user.uid != uid) {
      throw Exception('Pengguna belum login');
    }

    try {
      final recipeId = _collection(
        uid,
        'recipes',
      ).doc().id;

      final newRecipe = recipe.copyWith(
        id: recipeId,
      );

      final result = await _recipeApi.createRecipe(
        uid,
        newRecipe,
      );

      await _db.insertRecipe(result);

      if (!_isCurrent(uid, version)) return;

      _recipes.insert(0, result);

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menambahkan resep: $e');

      rethrow;
    }
  }

  // =========================
  // EDIT RESEP
  // =========================

  Future<void> updateRecipe(Recipe updated) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null || !_ownsRecipe(uid, updated.id)) {
      throw Exception(
        'Tidak memiliki akses mengubah resep',
      );
    }

    try {
      final result = await _recipeApi.updateRecipe(
        uid,
        updated,
      );

      await _db.insertRecipe(result);

      if (!_isCurrent(uid, version)) return;

      final index = _recipes.indexWhere(
        (r) => r.id == result.id,
      );

      if (index != -1) {
        _recipes[index] = result;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memperbarui resep: $e');

      rethrow;
    }
  }

  // =========================
  // HAPUS RESEP
  // =========================

  Future<void> deleteRecipe(String recipeId) async {
    final uid = _userId;
    final version = _loadVersion;

    if (uid == null || !_ownsRecipe(uid, recipeId)) {
      throw Exception(
        'Tidak memiliki akses menghapus resep',
      );
    }

    try {
      await _recipeApi.deleteRecipe(uid, recipeId);

      final batch = _firestore.batch();

      batch.delete(
        _collection(uid, 'favorites').doc(recipeId),
      );

      batch.delete(
        _collection(uid, 'notes').doc(recipeId),
      );

      await batch.commit();

      await _db.deleteRecipe(recipeId);

      if (!_isCurrent(uid, version)) return;

      _recipes.removeWhere(
        (r) => r.id == recipeId,
      );

      _favoriteIds.remove(recipeId);
      _notes.remove(recipeId);

      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menghapus resep: $e');

      rethrow;
    }
  }

  // =========================
  // INITIAL RECIPES
  // =========================

  void _seedInitialRecipes() {
    _recipes.addAll(const [
      Recipe(
        id: 'r_nasgor',
        name: 'Nasi Goreng Telur Kecap',
        category: RecipeCategory.nasi,
        description:
            'Menu andalan akhir bulan yang super cepat, gurih, dan cukup memakai bahan dapur kos.',
        ingredients: [
          '1 piring nasi putih dingin',
          '1 butir telur ayam',
          '2 siung bawang putih, cincang',
          '2 siung bawang merah, iris tipis',
          '1½ sdm kecap manis',
          '½ sdt garam & ¼ sdt merica',
          '1 sdm minyak goreng',
        ],
        steps: [
          'Panaskan minyak di wajan, tumis bawang merah dan bawang putih sampai harum.',
          'Geser bumbu ke pinggir wajan, masukkan telur lalu orak-arik sampai setengah matang.',
          'Masukkan nasi putih, aduk rata dengan telur dan bumbu.',
          'Tambahkan kecap manis, garam, dan merica. Masak dengan api besar 2–3 menit.',
          'Sajikan hangat bersama kerupuk atau irisan timun.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/3/3e/Nasi_goreng_indonesia.jpg/960px-Nasi_goreng_indonesia.jpg',
        emoji: '🍚',
        prepMinutes: 10,
        estimatedCost: 10000,
        servings: 1,
        difficulty: 'Mudah',
        accentColorValue: 0xFFC2410C,
      ),
      Recipe(
        id: 'r_mie',
        name: 'Mie Tek-Tek Pedas Kos',
        category: RecipeCategory.mie,
        description:
            'Mie instan naik kelas jadi ala abang gerobak dengan telur, sawi, dan kuah kental pedas.',
        ingredients: [
          '1 bungkus mie instan kuah',
          '1 butir telur ayam',
          '3 lembar sawi hijau, potong',
          '2 siung bawang putih, geprek',
          '3 buah cabai rawit, iris',
          '1 sdm kecap manis',
          '350 ml air',
        ],
        steps: [
          'Tumis bawang putih dan cabai rawit sampai wangi.',
          'Tuang air dan biarkan mendidih, lalu masukkan telur dan orak-arik pelan.',
          'Masukkan mie instan, sawi hijau, dan seluruh bumbu mie.',
          'Tambahkan kecap manis lalu masak hingga kuah agak mengental.',
          'Angkat dan sajikan selagi panas.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/10/Mi_goreng_tek-tek.JPG/960px-Mi_goreng_tek-tek.JPG',
        emoji: '🍜',
        prepMinutes: 12,
        estimatedCost: 9000,
        servings: 1,
        difficulty: 'Mudah',
        accentColorValue: 0xFFEA580C,
      ),
      Recipe(
        id: 'r_kangkung',
        name: 'Tumis Kangkung Bawang Putih',
        category: RecipeCategory.sayur,
        description:
            'Sayuran hijau segar rendah biaya yang tetap renyah dan cocok dipasangkan dengan lauk apa pun.',
        ingredients: [
          '1 ikat kangkung segar, petik dan cuci',
          '3 siung bawang putih, iris tipis',
          '2 siung bawang merah, iris tipis',
          '2 buah cabai merah keriting',
          '1 sdm saus tiram',
          '50 ml air & garam secukupnya',
        ],
        steps: [
          'Tumis bawang putih, bawang merah, dan cabai hingga harum dan agak layu.',
          'Masukkan kangkung dan sedikit air, aduk cepat dengan api besar.',
          'Tuang saus tiram dan sejumput garam, aduk merata.',
          'Masak cukup 2 menit agar warna kangkung tetap hijau segar.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Tumis_Kangkung.jpg/960px-Tumis_Kangkung.jpg',
        emoji: '🥬',
        prepMinutes: 10,
        estimatedCost: 8000,
        servings: 2,
        difficulty: 'Mudah',
        accentColorValue: 0xFF15803D,
      ),
      Recipe(
        id: 'r_telur',
        name: 'Telur Dadar Krispi Padang',
        category: RecipeCategory.lauk,
        description:
            'Telur dadar tebal dengan tepi renyah, wangi daun bawang, dan hemat untuk makan dua kali.',
        ingredients: [
          '2 butir telur ayam',
          '1 batang daun bawang, iris halus',
          '2 siung bawang merah, cincang',
          '1 sdm tepung terigu larut air',
          '½ sdt kaldu bubuk & garam',
          'Minyak goreng secukupnya',
        ],
        steps: [
          'Kocok telur bersama irisan daun bawang, bawang merah, larutan terigu, garam, dan kaldu.',
          'Panaskan minyak agak banyak di wajan cekung hingga benar-benar panas.',
          'Tuang adonan dari jarak sedikit tinggi agar tepinya berserat krispi.',
          'Balik sekali saat bagian bawah kecokelatan, masak hingga matang merata.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/FoodOmelete.jpg/960px-FoodOmelete.jpg',
        emoji: '🍳',
        prepMinutes: 12,
        estimatedCost: 11000,
        servings: 2,
        difficulty: 'Mudah',
        accentColorValue: 0xFFD97706,
      ),
      Recipe(
        id: 'r_ayam',
        name: 'Ayam Suwir Kemangi Pedas',
        category: RecipeCategory.lauk,
        description:
            'Lauk stok meal-prep untuk 2–3 hari kuliah, aromanya wangi kemangi dan cocok untuk bekal.',
        ingredients: [
          '250 gr dada ayam fillet',
          '1 genggam daun kemangi',
          '4 siung bawang merah & 3 siung bawang putih',
          '5 buah cabai rawit merah',
          '1 lembar daun salam & ½ sdt garam',
          '1 sdt gula pasir',
        ],
        steps: [
          'Rebus dada ayam dengan daun salam hingga matang, angkat dan suwir-suwir.',
          'Haluskan atau cincang kasar bawang merah, bawang putih, dan cabai.',
          'Tumis bumbu hingga harum dan matang, masukkan ayam suwir.',
          'Tambahkan sedikit air kaldu, garam, dan gula. Aduk hingga meresap.',
          'Masukkan daun kemangi sesaat sebelum api dimatikan.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/Ayam_Suwir_Rica-Rica_1.jpg/960px-Ayam_Suwir_Rica-Rica_1.jpg',
        emoji: '🍗',
        prepMinutes: 25,
        estimatedCost: 22000,
        servings: 3,
        difficulty: 'Sedang',
        accentColorValue: 0xFFE85D2A,
      ),
      Recipe(
        id: 'r_sop',
        name: 'Sop Sayur Bening Simpel',
        category: RecipeCategory.sayur,
        description:
            'Hangat dan menenangkan saat hujan atau kurang enak badan, cukup pakai satu panci rice cooker.',
        ingredients: [
          '1 buah wortel, potong bulat',
          '1 buah kentang kecil, potong dadu',
          '¼ bagian kol, sobek kasar',
          '1 batang daun seledri & daun bawang',
          '2 siung bawang putih, geprek',
          '600 ml air, garam & lada secukupnya',
        ],
        steps: [
          'Didihkan air bersama bawang putih geprek.',
          'Masukkan wortel dan kentang terlebih dahulu, masak 7 menit sampai agak empuk.',
          'Tambahkan kol, garam, dan lada. Masak 3 menit lagi.',
          'Taburi seledri dan daun bawang lalu sajikan hangat.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/ba/Soto_Soup.jpg/960px-Soto_Soup.jpg',
        emoji: '🍲',
        prepMinutes: 20,
        estimatedCost: 12000,
        servings: 2,
        difficulty: 'Mudah',
        accentColorValue: 0xFF2E7D5B,
      ),
      Recipe(
        id: 'r_pisang',
        name: 'Pisang Goreng Crispy Madu',
        category: RecipeCategory.cemilan,
        description:
            'Teman nugas malam yang manis dan renyah di luar, lembut di dalam.',
        ingredients: [
          '4 buah pisang kepok matang',
          '4 sdm tepung terigu',
          '1 sdm tepung beras (agar renyah)',
          '1 sdm gula pasir & sejumput garam',
          '80 ml air dingin',
          '1 sdm madu untuk topping',
        ],
        steps: [
          'Belah pisang bentuk kipas atau potong memanjang.',
          'Campur tepung terigu, tepung beras, gula, garam, dan air dingin hingga kental.',
          'Celupkan pisang ke adonan lalu goreng di minyak panas hingga keemasan.',
          'Tiriskan dan siram madu di atasnya sebelum disajikan.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e6/Pisang_goreng_klasik.jpg/960px-Pisang_goreng_klasik.jpg',
        emoji: '🍌',
        prepMinutes: 15,
        estimatedCost: 10000,
        servings: 2,
        difficulty: 'Mudah',
        accentColorValue: 0xFFBE185D,
      ),
      Recipe(
        id: 'r_esteh',
        name: 'Es Teh Lemon Madu',
        category: RecipeCategory.minuman,
        description:
            'Minuman segar hemat buatan sendiri untuk menemani siang hari yang panas.',
        ingredients: [
          '1 kantong teh celup',
          '½ buah jeruk lemon / nipis',
          '1½ sdm madu atau gula cair',
          '150 ml air panas',
          'Es batu secukupnya',
        ],
        steps: [
          'Seduh teh celup dalam air panas selama 3 menit, keluarkan kantong teh.',
          'Tambahkan madu atau gula cair, aduk rata selagi hangat.',
          'Peras lemon, aduk, lalu masukkan irisan 1–2 lemon.',
          'Tambahkan es batu secukupnya dan sajikan segera.',
        ],
        imageUrl:
            'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/79/Es_Teh_Lemon.jpg/960px-Es_Teh_Lemon.jpg',
        emoji: '🍋',
        prepMinutes: 5,
        estimatedCost: 5000,
        servings: 1,
        difficulty: 'Mudah',
        accentColorValue: 0xFF0284C7,
      ),
    ]);
  }
}