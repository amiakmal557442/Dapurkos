import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'models/user.dart';
import 'pages/welcome_page.dart';
import 'services/notification_service.dart';
import 'state/account_state.dart';
import 'state/recipe_state.dart';
import 'state/theme_state.dart';
import 'state/meal_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().initialize();

  runApp(
    MultiProvider(
      providers: [
        // =========================
        // ACCOUNT STATE
        // =========================
        ChangeNotifierProvider(
          create: (_) => AccountState(
            seedAccount: DapurKosApp.sampleUser,
          ),
        ),

        // =========================
        // THEME STATE
        // =========================
        ChangeNotifierProvider(
          create: (_) => ThemeState(),
        ),

        // =========================
        // RECIPE STATE PER ACCOUNT
        // =========================
        ChangeNotifierProxyProvider<AccountState, RecipeState>(
          create: (_) => RecipeState(),
          update: (_, account, recipe) {
            recipe!.setUserId(account.uid);
            return recipe;
          },
        ),

        // =========================
        // MEAL STATE PER ACCOUNT
        // =========================
        ChangeNotifierProxyProvider<AccountState, MealState>(
          create: (_) => MealState(),
          update: (_, account, meal) {
            meal!.setUserId(account.uid);
            return meal;
          },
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
    final themeMode = context.select<ThemeState, ThemeMode>(
      (state) => state.mode,
    );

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