import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../models/food.dart';

class DayPage extends StatelessWidget {
  final String dayId;
  const DayPage({super.key, required this.dayId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final day = state.week.firstWhere((d) => d.id == dayId);
    return Scaffold(
      appBar: AppBar(title: Text(day.name)),
      body: ListView.builder(
        itemCount: day.meals.length,
        itemBuilder: (context, idx) {
          final meal = day.meals[idx];
          final isEmpty = meal.foodIds.isEmpty;
          return Card(
            child: ExpansionTile(
              leading: isEmpty ? const Icon(Icons.warning, color: Colors.orange) : const Icon(Icons.restaurant_menu),
              title: Text(meal.name),
              children: [
                ...meal.foodIds.map((fid) {
                  final f = state.findFood(fid);
                  if (f == null) {
                    return ListTile(title: const Text('Unknown'), trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => state.removeFoodFromMeal(dayId, meal.id, fid)));
                  }
                  return ListTile(
                    title: Text(f.name),
                    subtitle: Text('${f.weightGrams} g'),
                    trailing: Wrap(spacing: 8, children: [
                      Chip(label: Icon(iconForMacro(f.macro), size: 16, color: Colors.white), backgroundColor: macroColor(f.macro).withAlpha(200)),
                      IconButton(icon: const Icon(Icons.delete), onPressed: () => state.removeFoodFromMeal(dayId, meal.id, fid))
                    ]),
                  );
                }),
                ListTile(
                  title: const Text('Add food'),
                  leading: const Icon(Icons.add),
                  onTap: () async {
                    final selected = await showDialog<String?>(
                        context: context,
                        builder: (ctx) {
                          return SimpleDialog(
                            title: const Text('Select food to add'),
                            children: state.foods
                                .map((f) => SimpleDialogOption(
                                      child: Row(
                                        children: [
                                          Chip(label: Icon(iconForMacro(f.macro), size: 16, color: Colors.white), backgroundColor: macroColor(f.macro).withAlpha(200)),
                                          const SizedBox(width: 8),
                                          Text('${f.name} • ${f.weightGrams}g'),
                                        ],
                                      ),
                                      onPressed: () => Navigator.of(ctx).pop(f.id),
                                    ))
                                .toList(),
                          );
                        });
                    if (selected != null) {
                      state.addFoodToMeal(dayId, meal.id, selected);
                    }
                  },
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
