
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:dapurkos/main.dart' as app;
import 'package:dapurkos/firebase_options.dart';
import 'package:dapurkos/pages/welcome_page.dart';
import 'package:dapurkos/pages/login_page.dart';
import 'package:dapurkos/pages/main_shell_page.dart';
import 'package:dapurkos/pages/home_page.dart';
import 'package:dapurkos/pages/profile_page.dart';
import 'package:dapurkos/widgets/custom_bottom_nav.dart';

Future<void> waitForWidget(
  WidgetTester tester,
  Finder finder, {
  int maxAttempts = 60,
}) async {
  for (int i = 0; i < maxAttempts; i++) {
    await tester.pump(const Duration(milliseconds: 500));

    if (finder.evaluate().isNotEmpty) return;
  }

  fail('Widget tidak ditemukan: $finder');
}

Future<void> waitForLogout(WidgetTester tester) async {
  for (int i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 500));

    if (FirebaseAuth.instance.currentUser == null) return;
  }

  fail('Firebase belum logout.');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const testEmail = String.fromEnvironment('TEST_EMAIL');
  const testPassword = String.fromEnvironment('TEST_PASSWORD');

  testWidgets(
    'Integration Test - Login, Profil, dan Logout',
    (WidgetTester tester) async {
      expect(
        testEmail.isNotEmpty && testPassword.isNotEmpty,
        isTrue,
        reason: 'Email dan password pengujian wajib diisi.',
      );

      // 1. Inisialisasi Firebase.
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await FirebaseAuth.instance.signOut();

      // 2. Jalankan aplikasi.
      await app.main();

      await waitForWidget(tester, find.byType(WelcomePage));

      expect(find.byType(WelcomePage), findsOneWidget);
      debugPrint('PASS: WelcomePage tampil.');

      // 3. Buka halaman Login.
      await tester.tap(find.text('Mulai Memasak'));
      await waitForWidget(tester, find.byType(LoginPage));

      expect(find.byType(LoginPage), findsOneWidget);
      debugPrint('PASS: LoginPage tampil.');

      final loginButton = find.widgetWithText(
        ElevatedButton,
        'Login',
      );

      expect(loginButton, findsOneWidget);

      // 4. Uji validasi form kosong.
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      debugPrint('PASS: Validasi form kosong.');

      // 5. Isi email dan password.
      final emailField = find.byType(TextFormField).at(0);
      final passwordField = find.byType(TextFormField).at(1);

      await tester.enterText(emailField, testEmail);
      await tester.enterText(passwordField, testPassword);
      await tester.pumpAndSettle();

      // 6. Login.
      await tester.tap(loginButton);

      await waitForWidget(tester, find.byType(MainShellPage));
      await waitForWidget(tester, find.byType(HomePage));

      expect(find.byType(MainShellPage), findsOneWidget);
      expect(find.byType(HomePage), findsOneWidget);
      expect(FirebaseAuth.instance.currentUser, isNotNull);
      expect(FirebaseAuth.instance.currentUser?.email, testEmail);

      debugPrint('PASS: Login berhasil.');
      debugPrint('PASS: HomePage tampil.');

      // 7. Buka halaman Profil.
      final profileTab = find.descendant(
        of: find.byType(CustomBottomNav),
        matching: find.byIcon(Icons.person_rounded),
      );

      expect(profileTab, findsOneWidget);

      await tester.tap(profileTab);
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);

      debugPrint('PASS: ProfilePage tampil.');

      // 8. Temukan tombol Keluar.
      final logoutTile = find.descendant(
        of: find.byType(ProfilePage),
        matching: find.widgetWithText(ListTile, 'Keluar'),
      );

      expect(logoutTile, findsOneWidget);

      await tester.ensureVisible(logoutTile);
      await tester.pumpAndSettle();

      await tester.tap(logoutTile);
      await tester.pumpAndSettle();

      // 9. Periksa dialog konfirmasi.
      expect(find.text('Konfirmasi Keluar'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);

      debugPrint('PASS: Dialog konfirmasi tampil.');

      // 10. Uji tombol Batal.
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Keluar'), findsNothing);
      expect(FirebaseAuth.instance.currentUser, isNotNull);

      debugPrint('PASS: Batal logout berhasil.');

      // 11. Buka kembali dialog konfirmasi.
      await tester.tap(logoutTile);
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Keluar'), findsOneWidget);

      // 12. Konfirmasi Keluar.
      final confirmLogout = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(
          ElevatedButton,
          'Keluar',
        ),
      );

      expect(confirmLogout, findsOneWidget);

      await tester.tap(confirmLogout);

      // 13. Pastikan kembali ke LoginPage.
      await waitForWidget(tester, find.byType(LoginPage));

      // 14. Pastikan sesi Firebase berakhir.
      await waitForLogout(tester);

      expect(find.byType(LoginPage), findsOneWidget);
      expect(FirebaseAuth.instance.currentUser, isNull);

      debugPrint('PASS: Logout berhasil.');
      debugPrint('PASS: Kembali ke LoginPage.');
      debugPrint('PASS: Sesi Firebase berakhir.');
    },
  );
}
