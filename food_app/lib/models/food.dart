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
