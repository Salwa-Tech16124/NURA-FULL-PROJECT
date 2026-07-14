import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/features/ai_chat/ai_chat_screen.dart';
import 'package:mobile/features/health/health_screen.dart';
import 'package:mobile/features/home/presentation/home_screen.dart';
import 'package:mobile/features/profile/profile_screen.dart';
import 'package:mobile/features/reports/reports_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    AiChatScreen(),
    HealthScreen(),
    ReportsScreen(),
    ProfileScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
    NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'AI Chat'),
    NavigationDestination(icon: Icon(Icons.favorite_rounded), label: 'Health'),
    NavigationDestination(icon: Icon(Icons.description_outlined), label: 'Reports'),
    NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.background,
        height: 72,
        selectedIndex: _currentIndex,
        onDestinationSelected: (value) => setState(() => _currentIndex = value),
        destinations: _destinations,
      ),
    );
  }
}
