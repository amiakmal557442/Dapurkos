import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/user.dart';
import 'pages/welcome_page.dart';
import 'state/account_state.dart';
import 'state/recipe_state.dart';
import 'state/theme_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    // Modul 7: MultiProvider placed above MaterialApp so all routes share state.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountState(seedAccount: DapurKosApp.sampleUser),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeState(),
        ),
        ChangeNotifierProvider(
          create: (_) => RecipeState(),
        ),
      ],
      child: const DapurKosApp(),
    ),
  );
}

class DapurKosApp extends StatelessWidget {
  const DapurKosApp({super.key});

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
      title: 'DapurKos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routes: {
        '/welcome': (_) => const WelcomePage(),
      },
      home: const WelcomePage(),
    );
  }
}
