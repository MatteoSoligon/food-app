import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'day_page.dart';
import '../theme.dart';
import '../models/food.dart';

class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final saved = state.savedWeekNames();
    String? _selectedSaved;
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(children: [
              Expanded(
                child: saved.isEmpty
                    ? const Text('No saved plans')
                    : DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedSaved,
                        hint: const Text('Load saved plan...'),
                        items: saved.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) {
                          if (v != null) state.loadSavedWeek(v);
                        },
                      ),
              ),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: state.week.length,
              itemBuilder: (context, i) {
        final day = state.week[i];
        // Determine if any meal is empty and gather macros used
        final emptyMeals = day.meals.where((m) => m.foodIds.isEmpty).length;
        final Map<Macronutrient, int> macroCounts = {};
        for (final m in day.meals) {
          for (final fid in m.foodIds) {
            final f = state.findFood(fid);
            if (f != null) macroCounts[f.macro] = (macroCounts[f.macro] ?? 0) + 1;
          }
        }

        return Card(
          child: ListTile(
            title: Text(day.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${day.meals.length} meals • $emptyMeals empty'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: macroCounts.entries.map((e) {
                    return Tooltip(
                      message: e.key.name,
                      child: Chip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(iconForMacro(e.key), size: 14, color: Colors.white),
                            const SizedBox(width: 6),
                            Text('${e.value}', style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                        backgroundColor: macroColor(e.key).withAlpha(220),
                      ),
                    );
                  }).toList(),
                )
              ],
            ),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DayPage(dayId: day.id))),
          ),
        );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.save),
        onPressed: () async {
          final name = await showDialog<String?>(
            context: context,
            builder: (ctx) {
              final tc = TextEditingController();
              return AlertDialog(
                title: const Text('Save current week plan'),
                content: TextField(controller: tc, decoration: const InputDecoration(labelText: 'Plan name')),
                actions: [
                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                  ElevatedButton(onPressed: () => Navigator.of(ctx).pop(tc.text.trim()), child: const Text('Save')),
                ],
              );
            },
          );
          if (name != null && name.isNotEmpty) {
            await state.saveCurrentWeekAs(name);
          }
        },
      ),
    );
  }
}
