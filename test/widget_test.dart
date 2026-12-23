import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_track/main.dart';
import 'package:habit_track/models/recipe.dart';
import 'package:habit_track/state/account_state.dart';
import 'package:habit_track/state/recipe_state.dart';
import 'package:habit_track/state/theme_state.dart';
import 'package:provider/provider.dart';

Widget _buildTestApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AccountState(seedAccount: DapurKosApp.sampleUser),
      ),
      ChangeNotifierProvider(create: (_) => ThemeState()),
      ChangeNotifierProvider(create: (_) => RecipeState()),
    ],
    child: const DapurKosApp(),
  );
}

void main() {
  testWidgets('WelcomePage displays DapurKos brand and account count', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());

    expect(find.text('DapurKos'), findsOneWidget);
    expect(find.text('Akun terdaftar: 1'), findsOneWidget);
    expect(find.text('Mulai Memasak'), findsOneWidget);
    expect(find.text('Daftar Akun Baru'), findsOneWidget);
  });

  testWidgets('Login with demo account opens DapurKos catalog', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());

    final startBtn = find.text('Mulai Memasak');
    await tester.ensureVisible(startBtn);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Akun contoh:'));
    await tester.pump();

    final loginBtn = find.text('Masuk ke DapurKos');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    expect(find.text('Halo, Akmal 👋'), findsOneWidget);
    expect(find.text('Mau masak hemat apa hari ini?'), findsOneWidget);
  });

  testWidgets('Logout confirmation from Drawer returns to LoginPage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());

    final startBtn = find.text('Mulai Memasak');
    await tester.ensureVisible(startBtn);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Akun contoh:'));
    await tester.pump();

    final loginBtn = find.text('Masuk ke DapurKos');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    // Open Drawer and tap Keluar
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Keluar'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali!'), findsOneWidget);
  });

  test('AccountState handles register, duplicate NIM, login, edit, and logout', () {
    final account = AccountState(seedAccount: DapurKosApp.sampleUser);
    expect(account.accounts.length, 1);
    expect(account.register(DapurKosApp.sampleUser), isFalse);
    expect(account.login('2210114001', 'wrong'), isFalse);
    expect(account.login('2210114001', '123456'), isTrue);

    account.updateProfile(
      name: 'Akmal Baru',
      email: 'baru@kampus.ac.id',
      age: 22,
    );
    expect(account.currentUser?.name, 'Akmal Baru');

    account.logout();
    expect(account.isLoggedIn, isFalse);
    expect(account.activities.first, contains('Logout'));
  });

  test('RecipeState filters, favorites, saves notes, and serializes Recipe', () {
    final state = RecipeState();
    expect(state.recipes.length, greaterThanOrEqualTo(6));

    // Filter by keyword
    state.setSearchQuery('kangkung');
    expect(state.filteredRecipes.length, 1);
    expect(state.filteredRecipes.first.id, 'r_kangkung');
    state.resetFilters();

    // Toggle favorite
    final wasFav = state.isFavorite('r_esteh');
    state.toggleFavorite('r_esteh');
    expect(state.isFavorite('r_esteh'), !wasFav);

    // Save & delete modification note
    state.saveNote('r_esteh', 'Tambah daun mint biar makin segar!');
    expect(state.getNote('r_esteh')?.content, contains('mint'));
    state.deleteNote('r_esteh');
    expect(state.getNote('r_esteh'), isNull);

    // JSON round-trip (ready for Modul 8/9 API & SQLite)
    final original = state.recipes.first;
    final restored = Recipe.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.category, original.category);
    expect(restored.ingredients.length, original.ingredients.length);
  });
}
