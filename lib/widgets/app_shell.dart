import 'package:flutter/material.dart';
import 'package:handymatch/constants/app_theme.dart';
import 'package:handymatch/screens/customer/customer_home_screen.dart';
import 'package:handymatch/screens/customer/customer_history_screen.dart';
import 'package:handymatch/screens/customer/map_screen.dart';
import 'package:handymatch/screens/worker/worker_home_screen.dart';
import 'package:handymatch/screens/worker/earnings_screen.dart';
import 'package:handymatch/screens/profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  final String role;
  final String uid;

  const AppShell({super.key, required this.role, required this.uid});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    _fadeController.reverse().then((_) {
      if (!mounted) return;
      setState(() => _currentIndex = index);
      _fadeController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = widget.role == 'customer';

    final List<Widget> tabs = isCustomer
        ? [
            CustomerHomeScreen(uid: widget.uid),
            MapScreen(uid: widget.uid),
            CustomerHistoryScreen(uid: widget.uid),
            const Center(child: Text('Chat')), // TODO: Implement Chat
            ProfileScreen(uid: widget.uid, role: widget.role),
          ]
        : [
            WorkerHomeScreen(uid: widget.uid),
            EarningsScreen(uid: widget.uid),
            const Center(child: Text('Chat')), // TODO: Implement Chat
            ProfileScreen(uid: widget.uid, role: widget.role),
          ];

    final List<NavigationDestination> customerDests = [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Icons.map_outlined),
        selectedIcon: Icon(Icons.map_rounded),
        label: 'Map',
      ),
      const NavigationDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history_rounded),
        label: 'History',
      ),
      const NavigationDestination(
        icon: Icon(Icons.chat_bubble_outline),
        selectedIcon: Icon(Icons.chat_bubble_rounded),
        label: 'Chat',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];

    final List<NavigationDestination> workerDests = [
      const NavigationDestination(
        icon: Icon(Icons.work_outline),
        selectedIcon: Icon(Icons.work_rounded),
        label: 'Jobs',
      ),
      const NavigationDestination(
        icon: Icon(Icons.analytics_outlined),
        selectedIcon: Icon(Icons.analytics_rounded),
        label: 'Earnings',
      ),
      const NavigationDestination(
        icon: Icon(Icons.chat_bubble_outline),
        selectedIcon: Icon(Icons.chat_bubble_rounded),
        label: 'Chat',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: IndexedStack(
          index: _currentIndex,
          children: tabs,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: context.divider, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          destinations: isCustomer ? customerDests : workerDests,
          animationDuration: const Duration(milliseconds: 300),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
      ),
    );
  }
}
