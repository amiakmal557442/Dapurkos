import 'package:flutter/foundation.dart';
import '../models/habit.dart';

class HabitState extends ChangeNotifier {
  HabitState() {
    _seedInitialData();
  }

  final List<Habit> _habits = [];
  // Map key: '${habitId}_$dateKey'
  final Map<String, HabitLog> _logs = {};

  DateTime _selectedDate = _dateOnly(DateTime.now());
  int _selectedMoodIndex = 2; // 0=marah, 1=sedih, 2=senang, 3=biasa, 4=semangat
  int _activeTabIndex = 0;
  int _quoteIndex = 0;
  bool _reminderEnabled = true;

  static const List<DailyQuote> _quotes = [
    DailyQuote(
      text: 'Kebiasaan kecil yang dilakukan setiap hari akan menciptakan perubahan besar.',
      author: 'James Clear',
    ),
    DailyQuote(
      text: 'Disiplin adalah jembatan antara tujuan dan pencapaian.',
      author: 'Jim Rohn',
    ),
    DailyQuote(
      text: 'Mulailah dari langkah paling ringan, yang penting konsisten.',
      author: 'habit_tracker',
    ),
    DailyQuote(
      text: 'Kita adalah apa yang kita lakukan secara berulang kali.',
      author: 'Aristoteles',
    ),
  ];

  List<Habit> get habits => List.unmodifiable(_habits);
  DateTime get selectedDate => _selectedDate;
  int get selectedMoodIndex => _selectedMoodIndex;
  int get activeTabIndex => _activeTabIndex;
  bool get reminderEnabled => _reminderEnabled;
  DailyQuote get currentQuote => _quotes[_quoteIndex % _quotes.length];

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  String _logKey(String habitId, DateTime date) =>
      '${habitId}_${habitDateKey(date)}';

  Habit? getHabitById(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return null;
    return _habits[index];
  }

  void setSelectedDate(DateTime date) {
    final normalized = _dateOnly(date);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void setActiveTab(int index) {
    if (index == _activeTabIndex) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setMood(int index) {
    if (index == _selectedMoodIndex) return;
    _selectedMoodIndex = index;
    notifyListeners();
  }

  void nextQuote() {
    _quoteIndex = (_quoteIndex + 1) % _quotes.length;
    notifyListeners();
  }

  void setReminderEnabled(bool value) {
    if (value == _reminderEnabled) return;
    _reminderEnabled = value;
    notifyListeners();
  }

  void addHabit(Habit habit) {
    _habits.add(habit);
    notifyListeners();
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    _logs.removeWhere((key, _) => key.startsWith('${habitId}_'));
    notifyListeners();
  }

  int getProgress(String habitId, [DateTime? date]) {
    final key = _logKey(habitId, date ?? _selectedDate);
    return _logs[key]?.progress ?? 0;
  }

  bool isHabitCompleted(String habitId, [DateTime? date]) {
    final key = _logKey(habitId, date ?? _selectedDate);
    return _logs[key]?.isCompleted ?? false;
  }

  int _stepFor(Habit habit) {
    if (habit.targetCount <= 5) return 1;
    if (habit.targetCount <= 30) return 10;
    if (habit.targetCount <= 100) return 15;
    if (habit.targetCount <= 500) return 100;
    return 250;
  }

  void incrementProgress(String habitId, [DateTime? date]) {
    final habit = getHabitById(habitId);
    if (habit == null) return;

    final targetDate = _dateOnly(date ?? _selectedDate);
    final key = _logKey(habitId, targetDate);
    final current = _logs[key]?.progress ?? 0;

    final nextProgress = current >= habit.targetCount
        ? 0 // Toggle off when tapped again while completed
        : (current + _stepFor(habit)).clamp(0, habit.targetCount);

    _logs[key] = HabitLog(
      habitId: habitId,
      dateKey: habitDateKey(targetDate),
      progress: nextProgress,
      isCompleted: nextProgress >= habit.targetCount,
    );
    notifyListeners();
  }

  void toggleHabitCompleted(String habitId, [DateTime? date]) {
    final habit = getHabitById(habitId);
    if (habit == null) return;

    final targetDate = _dateOnly(date ?? _selectedDate);
    final key = _logKey(habitId, targetDate);
    final completed = _logs[key]?.isCompleted ?? false;

    _logs[key] = HabitLog(
      habitId: habitId,
      dateKey: habitDateKey(targetDate),
      progress: completed ? 0 : habit.targetCount,
      isCompleted: !completed,
    );
    notifyListeners();
  }

  void resetProgress(String habitId, [DateTime? date]) {
    final targetDate = _dateOnly(date ?? _selectedDate);
    final key = _logKey(habitId, targetDate);
    _logs.remove(key);
    notifyListeners();
  }

  int getCompletedCount([DateTime? date]) {
    final targetDate = date ?? _selectedDate;
    return _habits.where((h) => isHabitCompleted(h.id, targetDate)).length;
  }

  double getCompletionRate([DateTime? date]) {
    if (_habits.isEmpty) return 0;
    return getCompletedCount(date) / _habits.length;
  }

  /// Consecutive completed days ending today (or yesterday if today isn't checked yet).
  int getStreak(String habitId) {
    final today = _dateOnly(DateTime.now());
    int streak = 0;
    int startOffset = isHabitCompleted(habitId, today) ? 0 : 1;

    for (int i = startOffset; i < 60; i++) {
      final day = today.subtract(Duration(days: i));
      if (isHabitCompleted(habitId, day)) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int getBestStreak() {
    if (_habits.isEmpty) return 0;
    int best = 0;
    for (final h in _habits) {
      final s = getStreak(h.id);
      if (s > best) best = s;
    }
    return best;
  }

  /// Returns completion ratio (0.0..1.0) for each of the last 7 days (oldest first).
  List<double> getLastSevenDaysRates() {
    final today = _dateOnly(DateTime.now());
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return getCompletionRate(day);
    });
  }

  List<DateTime> getLastSevenDays() {
    final today = _dateOnly(DateTime.now());
    return List.generate(7, (index) => today.subtract(Duration(days: 6 - index)));
  }

  int getTotalCompletedInLastSevenDays() {
    int total = 0;
    for (final day in getLastSevenDays()) {
      total += getCompletedCount(day);
    }
    return total;
  }

  int getTotalTargetInLastSevenDays() => _habits.length * 7;

  int getTotalSkippedInLastSevenDays() {
    final skipped = getTotalTargetInLastSevenDays() - getTotalCompletedInLastSevenDays();
    return skipped < 0 ? 0 : skipped;
  }

  int getWeeklySuccessPercent() {
    final target = getTotalTargetInLastSevenDays();
    if (target == 0) return 0;
    return ((getTotalCompletedInLastSevenDays() / target) * 100).round();
  }

  int getCompletedDaysThisWeekForHabit(String habitId) {
    int count = 0;
    for (final day in getLastSevenDays()) {
      if (isHabitCompleted(habitId, day)) count++;
    }
    return count;
  }

  void _seedInitialData() {
    final today = _dateOnly(DateTime.now());

    _habits.addAll(const [
      Habit(
        id: 'h_water',
        title: 'Minum Air Putih',
        description: 'Jaga hidrasi minimal 2 liter sepanjang hari saat kuliah dan beraktivitas.',
        category: HabitCategory.health,
        targetCount: 2000,
        unit: 'ml',
        targetPerWeek: 7,
        reminderTime: '08:00',
        iconKey: 'water',
        colorValue: 0xFF0E6BA8,
      ),
      Habit(
        id: 'h_study',
        title: 'Belajar Mobile Dev',
        description: 'Luangkan waktu fokus belajar Flutter, Provider, dan latihan kode.',
        category: HabitCategory.study,
        targetCount: 60,
        unit: 'menit',
        targetPerWeek: 6,
        reminderTime: '19:30',
        iconKey: 'code',
        colorValue: 0xFF3843FF,
      ),
      Habit(
        id: 'h_run',
        title: 'Olahraga / Lari',
        description: 'Lari santai atau pemanasan ringan agar tubuh tetap bugar.',
        category: HabitCategory.sport,
        targetCount: 30,
        unit: 'menit',
        targetPerWeek: 5,
        reminderTime: '06:30',
        iconKey: 'run',
        colorValue: 0xFFC24D2C,
      ),
      Habit(
        id: 'h_read',
        title: 'Baca Buku Referensi',
        description: 'Baca buku perkuliahan atau artikel teknis sebelum malam.',
        category: HabitCategory.study,
        targetCount: 20,
        unit: 'hal',
        targetPerWeek: 5,
        reminderTime: '20:30',
        iconKey: 'book',
        colorValue: 0xFF1F7A4C,
      ),
      Habit(
        id: 'h_sleep',
        title: 'Tidur Teratur',
        description: 'Tidur sebelum pukul 23:00 untuk menjaga konsentrasi esok hari.',
        category: HabitCategory.sleep,
        targetCount: 1,
        unit: 'kali',
        targetPerWeek: 7,
        reminderTime: '22:30',
        iconKey: 'sleep',
        colorValue: 0xFF7C3AED,
      ),
    ]);

    // Seed past 6 days with realistic history so streaks and charts look lively.
    final patterns = <String, List<bool>>{
      'h_water': [true, true, true, true, true, true],
      'h_study': [true, false, true, true, true, true],
      'h_run': [false, true, true, false, true, true],
      'h_read': [true, true, false, true, false, true],
      'h_sleep': [true, true, true, true, false, true],
    };

    for (final habit in _habits) {
      final history = patterns[habit.id] ?? [];
      for (int i = 0; i < history.length; i++) {
        final day = today.subtract(Duration(days: history.length - i));
        if (history[i]) {
          final key = _logKey(habit.id, day);
          _logs[key] = HabitLog(
            habitId: habit.id,
            dateKey: habitDateKey(day),
            progress: habit.targetCount,
            isCompleted: true,
          );
        }
      }
    }

    // Seed partial/completed state for today so the Home progress banner looks active.
    _logs[_logKey('h_water', today)] = HabitLog(
      habitId: 'h_water',
      dateKey: habitDateKey(today),
      progress: 1250,
      isCompleted: false,
    );
    _logs[_logKey('h_study', today)] = HabitLog(
      habitId: 'h_study',
      dateKey: habitDateKey(today),
      progress: 60,
      isCompleted: true,
    );
    _logs[_logKey('h_read', today)] = HabitLog(
      habitId: 'h_read',
      dateKey: habitDateKey(today),
      progress: 10,
      isCompleted: false,
    );
  }
}
