import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_track/main.dart';
import 'package:habit_track/state/account_state.dart';
import 'package:habit_track/state/habit_state.dart';
import 'package:habit_track/state/theme_state.dart';
import 'package:provider/provider.dart';

Widget _buildTestApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AccountState(seedAccount: HabitTrackApp.sampleUser),
      ),
      ChangeNotifierProvider(create: (_) => ThemeState()),
      ChangeNotifierProvider(create: (_) => HabitState()),
    ],
    child: const HabitTrackApp(),
  );
}

void main() {
  testWidgets('WelcomePage displays brand and registered account count', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());

    expect(find.text('habit_tracker'), findsOneWidget);
    expect(find.text('Akun terdaftar: 1'), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);
    expect(find.text('Daftar Akun Baru'), findsOneWidget);
  });

  testWidgets('Login with demo account navigates to HomePage', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());

    final startButton = find.text('Mulai Sekarang');
    await tester.ensureVisible(startButton);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali!'), findsOneWidget);

    // Tap demo account hint card to autofill NIM & password
    await tester.tap(find.textContaining('Akun contoh:'));
    await tester.pump();

    final loginButton = find.text('Masuk ke Beranda');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Halo, Akmal 👋'), findsOneWidget);
    expect(find.text('Minum Air Putih'), findsOneWidget);
  });

  testWidgets('Logout confirmation from Drawer returns to LoginPage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildTestApp());

    // Navigate to Login and sign in
    final startButton = find.text('Mulai Sekarang');
    await tester.ensureVisible(startButton);
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Akun contoh:'));
    await tester.pump();
    final loginButton = find.text('Masuk ke Beranda');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Open Drawer and tap Keluar
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Keluar'), findsOneWidget);

    // Confirm Keluar in dialog
    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pumpAndSettle();

    // Must return to LoginPage
    expect(find.text('Selamat datang kembali!'), findsOneWidget);
  });

  test('HabitState tracks completion toggle and streak correctly', () {
    final habitState = HabitState();
    expect(habitState.habits, isNotEmpty);

    final sleep = habitState.habits.firstWhere((h) => h.id == 'h_sleep');
    expect(habitState.isHabitCompleted(sleep.id), isFalse);

    habitState.toggleHabitCompleted(sleep.id);
    expect(habitState.isHabitCompleted(sleep.id), isTrue);
    expect(habitState.getStreak(sleep.id), greaterThanOrEqualTo(1));

    habitState.toggleHabitCompleted(sleep.id);
    expect(habitState.isHabitCompleted(sleep.id), isFalse);
  });

  test('AccountState handles register, duplicate NIM, login, edit, and logout', () {
    final account = AccountState(seedAccount: HabitTrackApp.sampleUser);
    expect(account.accounts.length, 1);
    expect(account.isLoggedIn, isFalse);

    // Duplicate NIM rejected
    final dup = account.register(HabitTrackApp.sampleUser);
    expect(dup, isFalse);

    // Login fails with wrong password
    expect(account.login('2210114001', 'wrong'), isFalse);

    // Login succeeds
    expect(account.login('2210114001', '123456'), isTrue);
    expect(account.isLoggedIn, isTrue);

    // Update profile reflects immediately
    account.updateProfile(
      name: 'Akmal Baru',
      email: 'baru@kampus.ac.id',
      age: 22,
    );
    expect(account.currentUser?.name, 'Akmal Baru');
    expect(account.currentUser?.age, 22);

    // Logout clears currentUser and records activity
    account.logout();
    expect(account.isLoggedIn, isFalse);
    expect(account.activities.first, contains('Logout'));
  });
}
