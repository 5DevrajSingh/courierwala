
import 'package:flutter/material.dart';
import 'package:new_courierwala_partner/pages/help_support.dart';
import 'package:new_courierwala_partner/pages/home_page.dart';
import 'package:new_courierwala_partner/pages/payment_page.dart';
import 'package:new_courierwala_partner/pages/profile_details.dart';
import 'package:new_courierwala_partner/pages/term_condition.dart';
import 'package:new_courierwala_partner/provider/driver_home_provider.dart';
import 'package:new_courierwala_partner/provider/order_provider.dart';
import 'package:new_courierwala_partner/splash_screen.dart';
import 'package:new_courierwala_partner/utility/pref_service.dart';
import 'package:provider/provider.dart';

import 'dashboard.dart';
import 'login_screen.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await PrefService.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DriverHomeProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        // aur bhi providers add kar sakte ho
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/dashboard': (context) => Dashboard(),
        // '/home': (context) => Homepage(),
        '/profileDetails': (context) => ProfileDetails(),
        '/helpSupport': (context) => HelpSupport(),
        '/termCondition': (context) => TermCondition(),
        '/paymentPage': (context) => PaymentPage(),



      },
    );

  }
}


