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
                    final selected = await showModalBottomSheet<String?>(
                      context: context,
                      isScrollControlled: true,
                      builder: (ctx) {
                        String query = '';
                        return StatefulBuilder(builder: (ctx, setState) {
                          final all = state.foods;
                          final filtered = query.isEmpty
                              ? all
                              : all.where((f) => f.name.toLowerCase().contains(query.toLowerCase())).toList();
                          final height = MediaQuery.of(ctx).size.height * 0.75;
                          return Padding(
                            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
                            child: SizedBox(
                              height: height,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Select food to add', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: TextField(
                                      autofocus: true,
                                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search foods'),
                                      onChanged: (v) => setState(() => query = v),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: filtered.isEmpty
                                        ? const Center(child: Text('No foods match'))
                                        : ListView.separated(
                                            itemCount: filtered.length,
                                            separatorBuilder: (_, __) => const Divider(height: 1),
                                            itemBuilder: (context, i) {
                                              final f = filtered[i];
                                              return ListTile(
                                                leading: Chip(label: Icon(iconForMacro(f.macro), size: 16, color: Colors.white), backgroundColor: macroColor(f.macro).withAlpha(200)),
                                                title: Text(f.name),
                                                subtitle: Text('${f.weightGrams} g'),
                                                onTap: () => Navigator.of(ctx).pop(f.id),
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        });
                      },
                    );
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
