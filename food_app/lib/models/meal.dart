class Meal {
  String id;
  String name; // breakfast, lunch, dinner
  List<String> foodIds; // reference FoodItem.id

  Meal({required this.id, required this.name, List<String>? foodIds})
      : foodIds = foodIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'foodIds': foodIds,
      };

  static Meal fromJson(Map<String, dynamic> m) => Meal(
        id: m['id'] as String,
        name: m['name'] as String,
        foodIds: List<String>.from(m['foodIds'] as List),
      );
}
