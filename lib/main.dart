import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'pages/welcome_page.dart';
import 'pages/main_shell_page.dart';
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

  // Periksa sesi login sebelum aplikasi ditampilkan.
  final accountState = AccountState();
  await accountState.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        // ACCOUNT STATE
        ChangeNotifierProvider<AccountState>.value(
          value: accountState,
        ),

        // THEME STATE
        ChangeNotifierProvider(
          create: (_) => ThemeState(),
        ),

        // RECIPE STATE PER ACCOUNT
        ChangeNotifierProxyProvider<AccountState, RecipeState>(
          create: (_) => RecipeState(),
          update: (_, account, recipe) {
            debugPrint('=== RECIPE PROVIDER ===');
            debugPrint('Login: ${account.isLoggedIn}');
            debugPrint('UID: ${account.uid}');

            recipe!.setUserId(account.uid);

            return recipe;
          },
        ),

        // MEAL STATE PER ACCOUNT
        ChangeNotifierProxyProvider<AccountState, MealState>(
          create: (_) => MealState(),
          update: (_, account, meal) {
            meal!.setUserId(account.uid);
            return meal;
          },
        ),
      ],
      child: DapurKosApp(
        initialLoggedIn: accountState.isLoggedIn,
      ),
    ),
  );
}

class DapurKosApp extends StatelessWidget {
  const DapurKosApp({
    super.key,
    this.initialLoggedIn = false,
  });

  final bool initialLoggedIn;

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
      home: initialLoggedIn
          ? const MainShellPage()
          : const WelcomePage(),
    );
  }
}