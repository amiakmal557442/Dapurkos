import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../widgets/app_drawer.dart';
import '../widgets/custom_bottom_nav.dart';
import 'explore_page.dart';
import 'habit_form_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'stats_page.dart';

class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  Future<void> _openCreateHabit(BuildContext context) async {
    final created = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => const HabitFormPage()),
    );
    if (!context.mounted || created == null) return;
    context.read<HabitState>().addHabit(created);
    context.read<AccountState>().logCustomActivity(
          'Menambah kebiasaan "${created.title}"',
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kebiasaan "${created.title}" ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Guard against null currentUser during logout transition (Modul 7).
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) return const Scaffold();

    final tabIndex = context.select<HabitState, int>((s) => s.activeTabIndex);

    return Scaffold(
      extendBody: true,
      drawer: const AppDrawer(),
      body: IndexedStack(
        index: tabIndex,
        children: const [
          HomePage(),
          ExplorePage(),
          StatsPage(),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: tabIndex,
        onTabSelected: (index) => context.read<HabitState>().setActiveTab(index),
        onAddPressed: () => _openCreateHabit(context),
      ),
    );
  }
}
