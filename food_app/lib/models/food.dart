import 'package:flutter/material.dart';

enum Macronutrient { carbs, protein, vegetable }

class FoodItem {
  String id;
  String name;
  Macronutrient macro;
  double weightGrams;
  bool archived;

  FoodItem({
    required this.id,
    required this.name,
    required this.macro,
    required this.weightGrams,
    this.archived = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'macro': macro.index,
        'weightGrams': weightGrams,
        'archived': archived,
      };

  static FoodItem fromJson(Map<String, dynamic> m) => FoodItem(
        id: m['id'] as String,
        name: m['name'] as String,
        macro: Macronutrient.values[m['macro'] as int],
        weightGrams: (m['weightGrams'] as num).toDouble(),
        archived: m['archived'] as bool,
      );
}
IconData iconForMacro(Macronutrient m) {
  switch (m) {
    case Macronutrient.carbs:
      return Icons.fastfood;
    case Macronutrient.protein:
      return Icons.fitness_center;
    case Macronutrient.vegetable:
      return Icons.eco;
  }
}
