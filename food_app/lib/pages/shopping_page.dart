import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/food.dart';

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
      appBar: AppBar(title: const Text('Shopping List')),
      body: ListView(
        children: list.map((e) {
          final FoodItem f = e['food'] as FoodItem;
          final int c = e['count'] as int;
          return ListTile(
            title: Text(f.name),
            subtitle: Text('${f.weightGrams} g • ${f.macro.name}'),
            trailing: Text('x$c'),
          );
        }).toList(),
      ),
    );
  }
}
