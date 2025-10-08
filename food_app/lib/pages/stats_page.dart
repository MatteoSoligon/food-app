import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/food.dart';
import '../models/day.dart';
import '../theme.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  DateTime _start = DateTime.now().subtract(const Duration(days: 6));
  DateTime _end = DateTime.now();

  Future<void> _pickStart(BuildContext context) async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: _end,
    );
    if (chosen != null) setState(() => _start = chosen);
  }

  Future<void> _pickEnd(BuildContext context) async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: _start,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (chosen != null) setState(() => _end = chosen);
  }

  Map<String, int> _computeCounts(AppState state) {
    // Map dates in [_start,_end] to weekdays and count food occurrences using weekly template
    final Map<String, int> counts = {};
    DateTime cur = DateTime(_start.year, _start.month, _start.day);
    final endDate = DateTime(_end.year, _end.month, _end.day);
    final weekdayNames = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

    while (!cur.isAfter(endDate)) {
      final wdIndex = cur.weekday - 1; // DateTime.weekday: 1=Mon
      final dayId = weekdayNames[wdIndex];
      final day = state.week.firstWhere((d) => d.id == dayId, orElse: () => DaySchedule(id: dayId, name: dayId, meals: []));
      for (final meal in day.meals) {
        for (final fid in meal.foodIds) {
          counts[fid] = (counts[fid] ?? 0) + 1;
        }
      }
      cur = cur.add(const Duration(days: 1));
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
      appBar: AppBar(title: const Text('Stats')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _pickStart(context),
                  icon: const Icon(Icons.calendar_today),
                  label: Text('Start: ${_start.toLocal().toString().split(' ')[0]}'),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: () => _pickEnd(context),
                  icon: const Icon(Icons.calendar_today),
                  label: Text('End: ${_end.toLocal().toString().split(' ')[0]}'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Refresh'),
                )
              ],
            ),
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
