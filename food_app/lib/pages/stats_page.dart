import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/food.dart';
import '../theme.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  // No date filters: statistics are computed from the current weekly template

  Map<String, int> _computeCounts(AppState state) {
    // Count each occurrence in the weekly template once (no date tracking available)
    final Map<String, int> counts = {};
    for (final day in state.week) {
      for (final meal in day.meals) {
        for (final fid in meal.foodIds) {
          counts[fid] = (counts[fid] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final counts = _computeCounts(state);

  // Compute macronutrient aggregates (by weight * occurrences)
    double totalWeight = 0;
    final Map<Macronutrient, double> macroWeights = {
      Macronutrient.carbs: 0,
      Macronutrient.protein: 0,
      Macronutrient.vegetable: 0,
    };

    counts.forEach((fid, occ) {
      final f = state.findFood(fid);
      if (f != null) {
        final w = f.weightGrams * occ;
        macroWeights[f.macro] = (macroWeights[f.macro] ?? 0) + w;
        totalWeight += w;
      }
    });

    final foods = state.foods.where((f) => counts.containsKey(f.id)).toList();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // No date filters: statistics reflect the current weekly template
            const SizedBox.shrink(),
            const SizedBox(height: 12),
            Text('Macronutrient distribution', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (totalWeight == 0) const Text('No scheduled foods in this range.'),
            if (totalWeight > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Single-line macro percentages with colored chips
                  Row(
                    children: Macronutrient.values.map((m) {
                      final w = macroWeights[m] ?? 0;
                      final pct = totalWeight > 0 ? (w / totalWeight) * 100.0 : 0.0;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Row(
                          children: [
                            Container(width: 12, height: 12, decoration: BoxDecoration(color: macroColor(m), borderRadius: BorderRadius.circular(3))),
                            const SizedBox(width: 6),
                            Text('${m.name[0].toUpperCase()}${m.name.substring(1)} ${pct.toStringAsFixed(0)}%'),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  // visual stacked bar
                  LayoutBuilder(builder: (context, constraints) {
                    return Row(
                      children: Macronutrient.values.map((m) {
                        final w = macroWeights[m] ?? 0;
                        final frac = totalWeight > 0 ? (w / totalWeight) : 0.0;
                        final width = (constraints.maxWidth) * frac;
                        return Container(width: width, height: 12, color: macroColor(m));
                      }).toList(),
                    );
                  })
                ],
              ),
            const Divider(),
            const SizedBox(height: 8),
            Text('Foods used in range', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: foods.map((f) {
                  final c = counts[f.id] ?? 0;
                  return ListTile(
                    title: Text(f.name),
                    subtitle: Text('${f.weightGrams} g • ${f.macro.name}'),
                    trailing: Text('x$c'),
                  );
                }).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
