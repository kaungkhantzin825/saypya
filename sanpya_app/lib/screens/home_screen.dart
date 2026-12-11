import 'package:flutter/material.dart';
import '../core/language_service.dart';
import '../widgets/glass_bottom_nav.dart';
import 'dashboard_tab.dart';
import 'courses_tab.dart';
import 'my_courses_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    DashboardTab(),
    CoursesTab(),
    MyCoursesTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Content flows behind the floating nav bar, so every tab body must add
      // AppConstants.navClearance to its bottom padding.
      extendBody: true,
      body: _tabs[_currentIndex],
      bottomNavigationBar: GlassBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        destinations: [
          NavDestination(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: tr('tab_dashboard'),
          ),
          NavDestination(
            icon: Icons.explore_outlined,
            activeIcon: Icons.explore,
            label: tr('tab_courses'),
          ),
          NavDestination(
            icon: Icons.book_outlined,
            activeIcon: Icons.book,
            label: tr('tab_my_courses'),
          ),
          NavDestination(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: tr('tab_profile'),
          ),
        ],
      ),
    );
  }
}
