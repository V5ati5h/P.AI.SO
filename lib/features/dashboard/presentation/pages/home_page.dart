import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/features/dashboard/presentation/controllers/home_controller.dart';
import 'package:pai_so/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:pai_so/features/transactions/presentation/pages/transaction_list_page.dart';
import 'package:pai_so/features/analytics/presentation/pages/analytics_page.dart';
import 'package:pai_so/features/ai_assistant/presentation/pages/ai_chat_page.dart';
import 'package:pai_so/features/profile/presentation/pages/profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static final _pages = <Widget>[
    const DashboardPage(),
    const TransactionListPage(),
    const AnalyticsPage(),
    const AiChatPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(HomeController());
    return Obx(() => Scaffold(
          body: IndexedStack(index: ctrl.currentIndex.value, children: _pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: ctrl.currentIndex.value,
            onDestinationSelected: ctrl.goTo,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Transactions'),
              NavigationDestination(icon: Icon(Icons.analytics_outlined), selectedIcon: Icon(Icons.analytics), label: 'Analytics'),
              NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI'),
              NavigationDestination(icon: Icon(Icons.person_outlined), selectedIcon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ));
  }
}
