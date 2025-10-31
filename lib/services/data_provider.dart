import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/food.dart';

class DataProvider {
  static Future<List<Food>> loadFoods() async {
    final String jsonString = await rootBundle.loadString('assets/foods.json');
    final List<dynamic> jsonData = json.decode(jsonString);
    return jsonData.map((e) => Food.fromJson(e)).toList();
  }

  static Food getFoodOfToday(List<Food> foods) {
    final int month = DateTime.now().month;
    final String season = (month >= 3 && month <= 5)
        ? 'spring'
        : (month >= 6 && month <= 8)
            ? 'summer'
            : (month >= 9 && month <= 11)
                ? 'autumn'
                : 'winter';

    final List<Food> seasonFoods =
        foods.where((f) => f.season.contains(season)).toList();
    seasonFoods.shuffle();
    return seasonFoods.first;
  }
}