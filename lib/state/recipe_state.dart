import 'package:flutter/foundation.dart';
import '../models/recipe.dart';

class RecipeState extends ChangeNotifier {
  RecipeState() {
    _seedInitialRecipes();
  }

  final List<Recipe> _recipes = [];
  final Set<String> _favoriteIds = {};
  final Map<String, RecipeNote> _notes = {};
  final List<String> _recentSearches = [];

  RecipeCategory? _selectedCategory;
  String _searchQuery = '';
  int? _maxBudget; // null = semua budget
  int _activeTabIndex = 0;

  List<Recipe> get recipes => List.unmodifiable(_recipes);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  RecipeCategory? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  int? get maxBudget => _maxBudget;
  int get activeTabIndex => _activeTabIndex;

  int get favoriteCount => _favoriteIds.length;
  int get notesCount => _notes.length;

  List<Recipe> get favoriteRecipes =>
      _recipes.where((r) => _favoriteIds.contains(r.id)).toList();

  List<Recipe> get notedRecipes =>
      _recipes.where((r) => _notes.containsKey(r.id)).toList();

  List<Recipe> get budgetRecipes =>
      _recipes.where((r) => r.estimatedCost <= 12000).toList();

  List<Recipe> get filteredRecipes {
    final q = _searchQuery.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesCategory =
          _selectedCategory == null || recipe.category == _selectedCategory;
      final matchesBudget =
          _maxBudget == null || recipe.estimatedCost <= _maxBudget!;
      final matchesQuery = q.isEmpty ||
          recipe.name.toLowerCase().contains(q) ||
          recipe.category.label.toLowerCase().contains(q) ||
          recipe.ingredients.any((i) => i.toLowerCase().contains(q));
      return matchesCategory && matchesBudget && matchesQuery;
    }).toList();
  }

  Recipe? getRecipeById(String id) {
    final idx = _recipes.indexWhere((r) => r.id == id);
    if (idx == -1) return null;
    return _recipes[idx];
  }

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  RecipeNote? getNote(String recipeId) => _notes[recipeId];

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

  void addRecentSearch(String term) {
    final cleaned = term.trim();
    if (cleaned.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == cleaned.toLowerCase(),
    );
    _recentSearches.insert(0, cleaned);
    if (_recentSearches.length > 8) {
      _recentSearches.removeLast();
    }
    notifyListeners();
  }

  void removeRecentSearch(String term) {
    _recentSearches.remove(term);
    notifyListeners();
  }

  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
  }

  void toggleFavorite(String recipeId) {
    if (_favoriteIds.contains(recipeId)) {
      _favoriteIds.remove(recipeId);
    } else {
      _favoriteIds.add(recipeId);
    }
    notifyListeners();
  }

  void saveNote(String recipeId, String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      _notes.remove(recipeId);
    } else {
      _notes[recipeId] = RecipeNote(
        recipeId: recipeId,
        content: trimmed,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void deleteNote(String recipeId) {
    if (!_notes.containsKey(recipeId)) return;
    _notes.remove(recipeId);
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void updateRecipe(Recipe updated) {
    final idx = _recipes.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;
    _recipes[idx] = updated;
    notifyListeners();
  }

  void deleteRecipe(String recipeId) {
    _recipes.removeWhere((r) => r.id == recipeId);
    _favoriteIds.remove(recipeId);
    _notes.remove(recipeId);
    notifyListeners();
  }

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
          'Seduh teh celup dengan air panas selama 3 menit, lalu angkat kantong teh.',
          'Tambahkan madu, aduk rata selagi masih hangat.',
          'Peras lemon dan masukkan 1–2 irisan tipis ke dalam gelas.',
          'Tambahkan es batu dan sajikan segera.',
        ],
        emoji: '🍋',
        prepMinutes: 5,
        estimatedCost: 5000,
        servings: 1,
        difficulty: 'Mudah',
        accentColorValue: 0xFF0369A1,
      ),
    ]);

    _favoriteIds.addAll(['r_nasgor', 'r_kangkung', 'r_ayam']);

    _notes['r_nasgor'] = RecipeNote(
      recipeId: 'r_nasgor',
      content: 'Tambahkan 1 sosis potong & ½ sdt bubuk bawang putih biar makin wangi!',
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
    );
    _notes['r_mie'] = RecipeNote(
      recipeId: 'r_mie',
      content: 'Airnya kurangi jadi 250 ml biar kuahnya lebih nyemek.',
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    _recentSearches.addAll(['Telur', 'Nasi Goreng', 'Pedas', 'Sayur']);
  }
}
