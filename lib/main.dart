import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/user.dart';
import 'pages/welcome_page.dart';
import 'state/account_state.dart';
import 'state/habit_state.dart';
import 'state/theme_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    // Modul 7: MultiProvider placed above MaterialApp so all routes share state.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountState(seedAccount: HabitTrackApp.sampleUser),
        ),
        ChangeNotifierProvider(create: (_) => ThemeState()),
        ChangeNotifierProvider(create: (_) => HabitState()),
      ],
      child: const HabitTrackApp(),
    ),
  );
}

class HabitTrackApp extends StatelessWidget {
  const HabitTrackApp({super.key});

  static const User sampleUser = User(
    name: 'Akmal Hidayat',
    nim: '2210114001',
    email: 'akmal@mahasiswa.ac.id',
    password: '123456',
    age: 21,
    role: 'Mahasiswa',
  );

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);

    return MaterialApp(
      title: 'habit_tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routes: {'/welcome': (_) => const WelcomePage()},
      home: const WelcomePage(),
    );
  }
}
