import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/food.dart';
import '../storage/hive_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final counts = state.foodUsageCount();
    final list = state.foods
        .where((f) => counts.containsKey(f.id))
        .map((f) => {'food': f, 'count': counts[f.id] ?? 0})
        .toList();
    return Scaffold(
      appBar: AppBar(),
      body: ValueListenableBuilder<Box<dynamic>>(
        valueListenable: shoppingBox().listenable(),
        builder: (context, box, _) {
          final curr = shoppingBox();
          return ListView.separated(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final e = list[index];
              final FoodItem f = e['food'] as FoodItem;
              final int c = e['count'] as int;
              final checked = curr.get(f.id, defaultValue: false) as bool;
              return ListTile(
                leading: Checkbox(
                  value: checked,
                  onChanged: (v) => curr.put(f.id, v ?? false),
                ),
                title: Text(f.name, style: checked ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
                subtitle: Text('${f.weightGrams} g'),
                trailing: Text('x$c', style: Theme.of(context).textTheme.labelSmall),
              );
            },
            separatorBuilder: (context, index) => const Divider(height: 1, thickness: 1),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.delete_sweep),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Clear checked items?'),
              content: const Text('This will uncheck all items in your shopping list.'),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Clear')),
              ],
            ),
          );
          if (confirm == true) {
            final box = shoppingBox();
            await box.clear();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked items cleared')));
          }
        },
      ),
    );
  }
}
