import 'meal.dart';

class DaySchedule {
  String id; // e.g., monday
  String name;
  List<Meal> meals;

  DaySchedule({required this.id, required this.name, List<Meal>? meals})
      : meals = meals ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'meals': meals.map((m) => m.toJson()).toList(),
      };

  static DaySchedule fromJson(Map<String, dynamic> m) => DaySchedule(
        id: m['id'] as String,
        name: m['name'] as String,
        meals: (m['meals'] as List)
            .map((e) => Meal.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}
