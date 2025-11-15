import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/data_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/food.dart';
import 'package:vibration/vibration.dart';

class DrawScreen extends StatefulWidget {
  @override
  _DrawScreenState createState() => _DrawScreenState();
}

class _DrawScreenState extends State<DrawScreen> with TickerProviderStateMixin {
  bool isDrawing = false;
  Food? todayFood;
  String lastDate = '';

  late AnimationController _controller;
  late AnimationController _buttonShakeController;
  List<Particle> particles = [];

  @override
  void initState() {
    super.initState();
    checkToday();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..addListener(() => setState(() {}));

    _buttonShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _buttonShakeController.dispose();
    super.dispose();
  }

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

  void drawFood() async {
    if (isDrawing) return;
    if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 100); // 震動 0.1 秒
    }
    setState(() => isDrawing = true);

    // 重置粒子
    particles = List.generate(80, (_) => Particle());

    // 按鈕震動
    _buttonShakeController.forward(from: 0);

    // 動畫開始
    _controller.forward(from: 0);

    await Future.delayed(const Duration(milliseconds: 1000));

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().substring(0, 10);

    final foods = await DataProvider.loadFoods();
    final food = DataProvider.getFoodOfToday(foods);

    await prefs.setString('last_draw_date', today);
    await prefs.setString(
      'today_food',
      jsonEncode({
        'name': food.name,
        'season': food.season,
        'type': food.type,
        'message': food.message,
        'benefits': food.benefits,
      }),
    );

    setState(() {
      todayFood = food;
      lastDate = today;
      isDrawing = false;
    });

    Navigator.pushNamed(context, '/quote', arguments: food);
  }

  @override
  Widget build(BuildContext context) {
    double scale = 1 + 0.2 * _controller.value;
    double shakeOffset = sin(_buttonShakeController.value * pi * 4) * 5;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F2),
      appBar: AppBar(
        title: Text('抽每日小語', style: GoogleFonts.notoSansTc(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade400,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // 粒子畫布
                CustomPaint(
                  size: const Size(200, 200),
                  painter: ParticlePainter(particles, _controller.value),
                ),
                // 主按鈕
                Transform.translate(
                  offset: Offset(shakeOffset, 0),
                  child: GestureDetector(
                    onTap: drawFood,
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green.shade400, Colors.teal.shade300],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.greenAccent.withOpacity(0.5 * (1 - _controller.value)),
                              blurRadius: 30,
                              spreadRadius: 15,
                            ),
                          ],
                        ),
                        child: Center(
                          child: isDrawing
                              ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 5)
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.spa, size: 50, color: Colors.white),
                                    SizedBox(height: 6),
                                    Text(
                                      '抽今日小語',
                                      style: TextStyle(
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
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/sponsor'),
              icon: const Icon(Icons.favorite, color: Colors.white),
              label: const Text('贊助 / 去廣告'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                textStyle: const TextStyle(fontSize: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 粒子類別
class Particle {
  late double dx, dy;
  late Color color;
  late double radius;
  late double size;
  Particle() {
    final rand = Random();
    double angle = rand.nextDouble() * 2 * pi;
    radius = 50 + rand.nextDouble() * 50;
    dx = cos(angle) * radius;
    dy = sin(angle) * radius;
    size = 5 + rand.nextDouble() * 5;
    color = Colors.primaries[rand.nextInt(Colors.primaries.length)].withOpacity(0.9);
  }
}

// 粒子畫家
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;
  ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var p in particles) {
      final paint = Paint()..color = p.color.withOpacity(1 - progress);
      double x = center.dx + p.dx * progress;
      double y = center.dy + p.dy * progress;
      canvas.drawCircle(Offset(x, y), p.size * (1 - progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}