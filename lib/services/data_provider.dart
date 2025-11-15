import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/food.dart';

class DataProvider {
  static Future<List<Food>> loadFoods() async {
    final String jsonString = await rootBundle.loadString('assets/foods.json');
    final List<dynamic> jsonData = json.decode(jsonString);
    return jsonData.map((e) => Food.fromJson(e)).toList();
  }

  static Food getFoodOfToday(List<Food> foods) {
    // 1️⃣ 取得當前月份，對應季節
    final int month = DateTime.now().month;
    final String season = (month >= 3 && month <= 5)
        ? 'spring'
        : (month >= 6 && month <= 8)
            ? 'summer'
            : (month >= 9 && month <= 11)
                ? 'autumn'
                : 'winter';

    // 2️⃣ 過濾當季食材
    final List<Food> seasonFoods =
        foods.where((f) => f.season.contains(season)).toList();

    if (seasonFoods.isEmpty) {
      // 若當季食材沒有資料，就回傳全部食材隨機一個
      foods.shuffle();
      return foods.first;
    }

    // 3️⃣ 用當天日期作為隨機種子，確保每天固定同一食材
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final int seed = int.parse(today.replaceAll('-', '')); // YYYYMMDD
    seasonFoods.shuffle(Random(seed));

    return seasonFoods.first;
  }
}