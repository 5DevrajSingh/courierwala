import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/pages/account_page.dart';
import 'package:new_courierwala_partner/pages/home_page.dart';
import 'package:new_courierwala_partner/pages/order_page.dart';
import 'package:new_courierwala_partner/utility/AppStrings.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {

  int _currentIndex = 0;

  final List<Widget> _pages = [
    Homepage(),
    OrderPage(),

    AccountPage(),
  ];

  void _onTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_shopping_cart),
            label: AppStrings.order,
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: AppStrings.account,
          ),
        ],
      ),
    );
  }
}
