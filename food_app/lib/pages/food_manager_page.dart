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
      appBar: AppBar(title: const Text('Foods')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(children: [
              Expanded(child: TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name'))),
              const SizedBox(width: 8),
              SizedBox(width: 100, child: TextField(controller: _weight, decoration: const InputDecoration(labelText: 'g'))),
              const SizedBox(width: 8),
              // Dropdown shows only the macro name to save horizontal space
              DropdownButton<Macronutrient>(
                value: _macro,
                items: Macronutrient.values
                    .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                    .toList(),
                onChanged: (v) => setState(() => _macro = v ?? Macronutrient.carbs),
              ),
            ]),
          ),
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
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
        child: SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              final name = _name.text.trim();
              final w = double.tryParse(_weight.text) ?? 0;
              if (name.isEmpty || w <= 0) return;
              final f = FoodItem(id: const Uuid().v4(), name: name, macro: _macro, weightGrams: w);
              state.addFood(f);
              _name.clear();
              _weight.clear();
            },
            child: const Text('Add'),
          ),
        ),
      ),
    );
  }
}
