import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:provider/provider.dart';

import 'package:dapurkos/state/account_state.dart';
import 'package:dapurkos/state/recipe_state.dart';

void main() {
  testWidgets('Menampilkan jumlah resep DapurKos', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => RecipeState(
          firestore: firestore,
          initializeDatabase: false,
        ),
        child: MaterialApp(
          home: Scaffold(
            body: Consumer<RecipeState>(
              builder: (context, state, child) {
                return Text(
                  'Jumlah resep: ${state.recipes.length}',
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Jumlah resep: 8'), findsOneWidget);
  });

  testWidgets('Pencarian resep memperbarui tampilan', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => RecipeState(
          firestore: firestore,
          initializeDatabase: false,
        ),
        child: MaterialApp(
          home: Scaffold(
            body: Consumer<RecipeState>(
              builder: (context, state, child) {
                return Column(
                  children: [
                    TextField(
                      onChanged: state.setSearchQuery,
                    ),
                    for (final recipe
                        in state.filteredRecipes)
                      Text(recipe.name),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(
      find.text('Nasi Goreng Telur Kecap'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField),
      'kangkung',
    );

    await tester.pump();

    expect(
      find.text('Tumis Kangkung Bawang Putih'),
      findsOneWidget,
    );

    expect(
      find.text('Nasi Goreng Telur Kecap'),
      findsNothing,
    );
  });

  testWidgets('Status awal akun belum login', (
    tester,
  ) async {
    final account = AccountState(
      firebaseAuth: MockFirebaseAuth(),
      firestore: FakeFirebaseFirestore(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: account,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer<AccountState>(
              builder: (context, state, child) {
                return Text(
                  state.isLoggedIn
                      ? 'Sudah login'
                      : 'Belum login',
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Belum login'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    account.dispose();
  });
}