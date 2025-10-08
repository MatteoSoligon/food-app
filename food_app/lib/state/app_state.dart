import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/food.dart';
import '../models/day.dart';
import '../models/meal.dart';
import '../storage/hive_storage.dart';

class AppState extends ChangeNotifier {

  List<FoodItem> foods = [];
  List<DaySchedule> week = [];

  AppState() {
    _initDefaults();
    _load();
  }

  void _initDefaults() {
    final names = [
      ['monday', 'Monday'],
      ['tuesday', 'Tuesday'],
      ['wednesday', 'Wednesday'],
      ['thursday', 'Thursday'],
      ['friday', 'Friday'],
      ['saturday', 'Saturday'],
      ['sunday', 'Sunday'],
    ];
    if (week.isEmpty) {
      week = names
          .map((n) => DaySchedule(id: n[0], name: n[1], meals: [
                Meal(id: '${n[0]}-breakfast', name: 'Breakfast'),
                Meal(id: '${n[0]}-lunch', name: 'Lunch'),
                Meal(id: '${n[0]}-dinner', name: 'Dinner'),
              ]))
          .toList();
    }
  }

  Future<void> _load() async {
    // Load from Hive boxes (maps stored as JSON-compatible maps)
    final fBox = foodsBox();
    final wBox = weekBox();

    if (fBox.isNotEmpty) {
      foods = fBox.keys
          .map((k) {
            final v = fBox.get(k);
            if (v is Map) return FoodItem.fromJson(Map<String, dynamic>.from(v));
            if (v is String) return FoodItem.fromJson(Map<String, dynamic>.from(jsonDecode(v)));
            return null;
          })
          .whereType<FoodItem>()
          .toList();
    }

    if (wBox.isNotEmpty) {
      week = wBox.keys
          .map((k) {
            final v = wBox.get(k);
            if (v is Map) return DaySchedule.fromJson(Map<String, dynamic>.from(v));
            if (v is String) return DaySchedule.fromJson(Map<String, dynamic>.from(jsonDecode(v)));
            return null;
          })
          .whereType<DaySchedule>()
          .toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final fBox = foodsBox();
    final wBox = weekBox();

    // Write changed items individually for performance
    for (final f in foods) {
      await fBox.put(f.id, f.toJson());
    }

    for (final d in week) {
      await wBox.put(d.id, d.toJson());
    }
  }

  // Saved week plans
  List<String> savedWeekNames() {
    final box = savedWeeksBox();
    return box.keys.cast<String>().toList();
  }

  Future<void> saveCurrentWeekAs(String name) async {
    final box = savedWeeksBox();
    await box.put(name, week.map((d) => d.toJson()).toList());
  }

  Future<void> loadSavedWeek(String name) async {
    final box = savedWeeksBox();
    final data = box.get(name);
    if (data is List) {
      week = data.map((e) => DaySchedule.fromJson(Map<String, dynamic>.from(e))).toList();
      _save();
      notifyListeners();
    }
  }

  // Food management
  void addFood(FoodItem f) {
    foods.add(f);
    _save();
    notifyListeners();
  }

  void updateFood(FoodItem f) {
    final idx = foods.indexWhere((e) => e.id == f.id);
    if (idx != -1) {
      foods[idx] = f;
      _save();
      notifyListeners();
    }
  }

  void archiveFood(String id, bool archived) {
    final idx = foods.indexWhere((e) => e.id == id);
    if (idx != -1) {
      foods[idx].archived = archived;
      _save();
      notifyListeners();
    }
  }

  /// Permanently remove a food and delete its references from all meals.
  void removeFood(String id) {
    // remove from foods list
    foods.removeWhere((f) => f.id == id);
    // remove any references from meals in the week
    for (final day in week) {
      for (final meal in day.meals) {
        meal.foodIds.removeWhere((fid) => fid == id);
      }
    }
    _save();
    notifyListeners();
  }

  // Week/Meals
  void addFoodToMeal(String dayId, String mealId, String foodId) {
    final day = week.firstWhere((d) => d.id == dayId, orElse: () => throw StateError('Day not found'));
    final meal = day.meals.firstWhere((m) => m.id == mealId, orElse: () => throw StateError('Meal not found'));
    meal.foodIds.add(foodId);
    _save();
    notifyListeners();
  }

  void removeFoodFromMeal(String dayId, String mealId, String foodId) {
    final day = week.firstWhere((d) => d.id == dayId);
    final meal = day.meals.firstWhere((m) => m.id == mealId);
    meal.foodIds.remove(foodId);
    _save();
    notifyListeners();
  }

  FoodItem? findFood(String id) {
    try {
      return foods.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  // Simple stats: count usage per food in past week (based on current week schedule)
  Map<String, int> foodUsageCount() {
    final Map<String, int> counts = {};
    for (final d in week) {
      for (final m in d.meals) {
        for (final fid in m.foodIds) {
          counts[fid] = (counts[fid] ?? 0) + 1;
        }
      }
    }
    return counts;
  }
}
