import 'package:flutter/material.dart';
import 'screens/draw_screen.dart';
import 'screens/quote_screen.dart';
import 'screens/sponsor_screen.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize(); // 初始化廣告
  runApp(VeganDailyApp());
}

class VeganDailyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vegan Daily',
      theme: ThemeData(primarySwatch: Colors.green),
      initialRoute: '/draw',
      routes: {
        '/draw': (context) => DrawScreen(),
        '/quote': (context) => QuoteScreen(),
        '/sponsor': (context) => SponsorScreen(),
      },
    );
  }
}