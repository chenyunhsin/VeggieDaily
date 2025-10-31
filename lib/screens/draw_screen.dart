import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/data_provider.dart';
import '../models/food.dart';
import 'package:google_fonts/google_fonts.dart';

class DrawScreen extends StatefulWidget {
  @override
  _DrawScreenState createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> {
  bool isDrawing = false;
  Food? todayFood;
  String lastDate = '';

  @override
  void initState() {
    super.initState();
    checkToday();
  }

  // 檢查今天是否已抽過
  void checkToday() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    lastDate = prefs.getString('last_draw_date') ?? '';
    String today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastDate == today) {
      String? foodJson = prefs.getString('today_food');
      if (foodJson != null) {
        todayFood = Food.fromJson(Map<String, dynamic>.from(jsonDecode(foodJson)));
      }
    }
    setState(() {});
  }

  // 抽籤
  void drawFood() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().substring(0, 10);

    // 今天已抽過，直接跳轉
    if (lastDate == today && todayFood != null) {
      Navigator.pushNamed(context, '/quote', arguments: todayFood);
      return;
    }

    setState(() => isDrawing = true);

    // 模擬抽籤延遲
    await Future.delayed(Duration(milliseconds: 500));

    final foods = await DataProvider.loadFoods();
    final food = DataProvider.getFoodOfToday(foods);

    // 儲存今天抽到的食材
    await prefs.setString('last_draw_date', today);
    await prefs.setString('today_food', jsonEncode({
      'name': food.name,
      'season': food.season,
      'type': food.type,
      'message': food.message,
      'benefits': food.benefits,
    }));

    setState(() {
      todayFood = food;
      lastDate = today;
      isDrawing = false;
    });

    Navigator.pushNamed(context, '/quote', arguments: food);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F6F2),
      appBar: AppBar(
        title: Text(
          '抽每日小語',
          style: GoogleFonts.notoSansTc(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green.shade400,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 抽籤按鈕
            GestureDetector(
              onTap: drawFood,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: isDrawing ? 150 : 130,
                height: isDrawing ? 150 : 130,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade400, Colors.teal.shade300],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.shade200,
                      blurRadius: 25,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Center(
                  child: isDrawing
                      ? CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 5,
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.spa, size: 50, color: Colors.white),
                            SizedBox(height: 6),
                            Text(
                              '抽今日小語',
                              style: GoogleFonts.notoSansTc(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            SizedBox(height: 40),

            // 贊助按鈕
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/sponsor'),
              icon: Icon(Icons.favorite, color: Colors.white),
              label: Text('贊助 / 去廣告'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade400,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                textStyle: TextStyle(fontSize: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}