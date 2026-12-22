import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum HabitCategory {
  study('Belajar', Icons.menu_book_rounded, AppColors.pastelMint, Color(0xFF1F7A4C)),
  sport('Olahraga', Icons.directions_run_rounded, AppColors.pastelPeach, Color(0xFFC24D2C)),
  sleep('Tidur', Icons.bedtime_rounded, AppColors.pastelLavender, Color(0xFF3843FF)),
  health('Kesehatan', Icons.water_drop_rounded, AppColors.pastelSky, Color(0xFF0E6BA8)),
  mindfulness('Fokus', Icons.self_improvement_rounded, AppColors.pastelButter, Color(0xFF9C6B00));

  const HabitCategory(this.label, this.icon, this.pastelColor, this.accentColor);

  final String label;
  final IconData icon;
  final Color pastelColor;
  final Color accentColor;
}

class Habit {
  final String id;
  final String title;
  final String description;
  final HabitCategory category;
  final int targetCount;
  final String unit;
  final int targetPerWeek;
  final String reminderTime; // Format: HH:mm
  final String iconKey;
  final int colorValue;

  const Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.targetCount,
    required this.unit,
    required this.targetPerWeek,
    required this.reminderTime,
    required this.iconKey,
    required this.colorValue,
  });

  Color get color => Color(colorValue);
  IconData get icon => habitIconFromKey(iconKey);

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    HabitCategory? category,
    int? targetCount,
    String? unit,
    int? targetPerWeek,
    String? reminderTime,
    String? iconKey,
    int? colorValue,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      targetCount: targetCount ?? this.targetCount,
      unit: unit ?? this.unit,
      targetPerWeek: targetPerWeek ?? this.targetPerWeek,
      reminderTime: reminderTime ?? this.reminderTime,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
    );
  }
}

class HabitLog {
  final String habitId;
  final String dateKey; // Format: yyyy-MM-dd
  final int progress;
  final bool isCompleted;

  const HabitLog({
    required this.habitId,
    required this.dateKey,
    required this.progress,
    required this.isCompleted,
  });

  HabitLog copyWith({
    int? progress,
    bool? isCompleted,
  }) {
    return HabitLog(
      habitId: habitId,
      dateKey: dateKey,
      progress: progress ?? this.progress,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class HabitTemplate {
  final String title;
  final String subtitle;
  final String description;
  final HabitCategory category;
  final int targetCount;
  final String unit;
  final int targetPerWeek;
  final String reminderTime;
  final String iconKey;
  final int colorValue;

  const HabitTemplate({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.category,
    required this.targetCount,
    required this.unit,
    required this.targetPerWeek,
    required this.reminderTime,
    required this.iconKey,
    required this.colorValue,
  });
}

class DailyQuote {
  final String text;
  final String author;

  const DailyQuote({
    required this.text,
    required this.author,
  });
}

String habitDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

const Map<String, IconData> habitIconOptions = {
  'water': Icons.water_drop_rounded,
  'run': Icons.directions_run_rounded,
  'book': Icons.menu_book_rounded,
  'sleep': Icons.bedtime_rounded,
  'fitness': Icons.fitness_center_rounded,
  'meditate': Icons.self_improvement_rounded,
  'code': Icons.code_rounded,
  'journal': Icons.edit_note_rounded,
  'walk': Icons.directions_walk_rounded,
  'swim': Icons.pool_rounded,
  'plant': Icons.spa_rounded,
  'music': Icons.headphones_rounded,
};

IconData habitIconFromKey(String key) {
  return habitIconOptions[key] ?? Icons.check_circle_outline_rounded;
}

const List<int> habitColorOptions = [
  0xFF3843FF, // Royal blue
  0xFF1F7A4C, // Forest mint
  0xFFC24D2C, // Warm terracotta
  0xFF0E6BA8, // Ocean blue
  0xFF7C3AED, // Soft violet
  0xFFD97706, // Amber
];

const List<HabitTemplate> defaultHabitTemplates = [
  HabitTemplate(
    title: 'Jalan Pagi',
    subtitle: '30 menit',
    description: 'Jalan santai setiap pagi untuk menjaga stamina dan suasana hati.',
    category: HabitCategory.sport,
    targetCount: 30,
    unit: 'menit',
    targetPerWeek: 6,
    reminderTime: '06:30',
    iconKey: 'walk',
    colorValue: 0xFFC24D2C,
  ),
  HabitTemplate(
    title: 'Membaca Buku',
    subtitle: '20 halaman',
    description: 'Baca buku referensi kuliah atau pengembangan diri tanpa distraksi.',
    category: HabitCategory.study,
    targetCount: 20,
    unit: 'halaman',
    targetPerWeek: 5,
    reminderTime: '20:00',
    iconKey: 'book',
    colorValue: 0xFF1F7A4C,
  ),
  HabitTemplate(
    title: 'Tidur Tepat Waktu',
    subtitle: '1 kali',
    description: 'Kurangi layar 30 menit sebelum tidur agar istirahat lebih berkualitas.',
    category: HabitCategory.sleep,
    targetCount: 1,
    unit: 'kali',
    targetPerWeek: 7,
    reminderTime: '22:30',
    iconKey: 'sleep',
    colorValue: 0xFF3843FF,
  ),
  HabitTemplate(
    title: 'Latihan Coding',
    subtitle: '45 menit',
    description: 'Kerjakan soal algoritma atau kembangkan proyek Flutter secara rutin.',
    category: HabitCategory.study,
    targetCount: 45,
    unit: 'menit',
    targetPerWeek: 5,
    reminderTime: '19:00',
    iconKey: 'code',
    colorValue: 0xFF7C3AED,
  ),
  HabitTemplate(
    title: 'Berenang',
    subtitle: '30 menit',
    description: 'Olahraga ringan seluruh tubuh untuk melatih pernapasan dan daya tahan.',
    category: HabitCategory.sport,
    targetCount: 30,
    unit: 'menit',
    targetPerWeek: 2,
    reminderTime: '16:30',
    iconKey: 'swim',
    colorValue: 0xFF0E6BA8,
  ),
  HabitTemplate(
    title: 'Jurnal Harian',
    subtitle: '1 catatan',
    description: 'Tulis 3 hal yang disyukuri dan prioritas utama besok pagi.',
    category: HabitCategory.mindfulness,
    targetCount: 1,
    unit: 'catatan',
    targetPerWeek: 7,
    reminderTime: '21:15',
    iconKey: 'journal',
    colorValue: 0xFFD97706,
  ),
];
