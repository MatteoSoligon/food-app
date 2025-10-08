import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../state/app_state.dart';
import '../models/food.dart';
import '../theme.dart';

class FoodManagerPage extends StatefulWidget {
  const FoodManagerPage({super.key});

  @override
  State<FoodManagerPage> createState() => _FoodManagerPageState();
}

class _FoodManagerPageState extends State<FoodManagerPage> {
  final _name = TextEditingController();
  final _weight = TextEditingController();
  Macronutrient _macro = Macronutrient.carbs;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: state.foods.map((f) {
                return ListTile(
                  leading: Chip(
                    label: 
                    Icon(iconForMacro(f.macro), size:  14, color: Colors.white),
                    backgroundColor: macroColor(f.macro).withAlpha(200),
                  ),
                  title: Text(f.name),
                  subtitle: Text('${f.weightGrams} g'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete food?'),
                          content: Text('Are you sure you want to permanently delete "${f.name}"? This will remove it from any meals.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) state.removeFood(f.id);
                    },
                  ),
                );
              }).toList(),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // show a dialog with the add-food form
          await showDialog<void>(
            context: context,
            builder: (ctx) {
              Macronutrient macroVar = _macro;
              return StatefulBuilder(builder: (ctx2, setState2) {
                return AlertDialog(
                  title: const Text('Add food'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
                      const SizedBox(height: 8),
                      TextField(controller: _weight, decoration: const InputDecoration(labelText: 'g'), keyboardType: TextInputType.number),
                      const SizedBox(height: 8),
                      DropdownButton<Macronutrient>(
                        value: macroVar,
                        items: Macronutrient.values
                            .map((m) => DropdownMenuItem(value: m, child: Row(children: [Icon(iconForMacro(m), size: 16), const SizedBox(width: 8), Text(m.name)])))
                            .toList(),
                        onChanged: (v) => setState2(() => macroVar = v ?? Macronutrient.carbs),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx2).pop(), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () {
                        final name = _name.text.trim();
                        final w = double.tryParse(_weight.text) ?? 0;
                        if (name.isEmpty || w <= 0) return;
                        final f = FoodItem(id: const Uuid().v4(), name: name, macro: macroVar, weightGrams: w);
                        state.addFood(f);
                        _name.clear();
                        _weight.clear();
                        setState(() => _macro = macroVar);
                        Navigator.of(ctx2).pop();
                      },
                      child: const Text('Add'),
                    ),
                  ],
                );
              });
            },
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
