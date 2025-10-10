import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../state/app_state.dart';
import '../models/food.dart';
import '../theme.dart';

enum _SortOption { nameAsc, nameDesc, macro }

class FoodManagerPage extends StatefulWidget {
  const FoodManagerPage({super.key});

  @override
  State<FoodManagerPage> createState() => _FoodManagerPageState();
}

class _FoodManagerPageState extends State<FoodManagerPage> {
  final _name = TextEditingController();
  final _weight = TextEditingController();
  Macronutrient _macro = Macronutrient.carbs;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  _SortOption _sort = _SortOption.nameAsc;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // Apply filter
    final filtered = state.foods.where((f) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      final byName = f.name.toLowerCase().contains(q);
      final byMacro = f.macro.name.toLowerCase().contains(q);
      return byName || byMacro;
    }).toList();

    // Apply sort
    filtered.sort((a, b) {
      if (_sort == _SortOption.nameAsc) return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      if (_sort == _SortOption.nameDesc) return b.name.toLowerCase().compareTo(a.name.toLowerCase());
      if (_sort == _SortOption.macro) return a.macro.index.compareTo(b.macro.index);
      return 0;
    });

    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              setState(() {
                switch (v) {
                  case 'name_asc':
                    _sort = _SortOption.nameAsc;
                    break;
                  case 'name_desc':
                    _sort = _SortOption.nameDesc;
                    break;
                  case 'macro':
                    _sort = _SortOption.macro;
                    break;
                }
              });
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'name_asc', child: Text('Name (A → Z)')),
              const PopupMenuItem(value: 'name_desc', child: Text('Name (Z → A)')),
              const PopupMenuItem(value: 'macro', child: Text('Macro')),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search by name or macro',
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: filtered.map((f) {
                return ListTile(
                  leading: Chip(
                    label: Icon(iconForMacro(f.macro), size: 14, color: Colors.white),
                    backgroundColor: macroColor(f.macro).withAlpha(200),
                  ),
                  title: Text(f.name),
                  subtitle: Text('${f.weightGrams} g'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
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
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // show a modal bottom sheet with the add-food form (better for keyboards)
          final selectedMacro = await showModalBottomSheet<Macronutrient?>(
            context: context,
            isScrollControlled: true,
            builder: (ctx) {
              Macronutrient macroVar = _macro;
              return Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
                child: StatefulBuilder(builder: (ctx2, setState2) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Add food', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx2).pop()),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
                          const SizedBox(height: 8),
                          TextField(controller: _weight, decoration: const InputDecoration(labelText: 'g'), keyboardType: TextInputType.number),
                          const SizedBox(height: 8),
                          // Choose macro with tappable rows (avoids deprecated RadioListTile API)
                          Column(
                            children: Macronutrient.values.map((m) {
                              final selected = macroVar == m;
                              return ListTile(
                                leading: Icon(iconForMacro(m), size: 18, color: selected ? Theme.of(ctx2).colorScheme.primary : null),
                                title: Text(m.name),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                trailing: selected ? Icon(Icons.check, color: Theme.of(ctx2).colorScheme.primary) : null,
                                onTap: () => setState2(() => macroVar = m),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16,  width: double.infinity),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(onPressed: () => Navigator.of(ctx2).pop(), child: const Text('Cancel')),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 36),
                                  textStyle: const TextStyle(fontSize: 20),
                                ),
                                onPressed: () {
                                  final name = _name.text.trim();
                                  final w = double.tryParse(_weight.text) ?? 0;
                                  if (name.isEmpty || w <= 0) return;
                                  final f = FoodItem(id: const Uuid().v4(), name: name, macro: macroVar, weightGrams: w);
                                  state.addFood(f);
                                  _name.clear();
                                  _weight.clear();
                                  // return the macro chosen so the parent can remember it
                                  Navigator.of(ctx2).pop(macroVar);
                                },
                                child: const Text('Add', style: TextStyle(fontSize: 16)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          );
          if (selectedMacro != null) {
            setState(() => _macro = selectedMacro);
            }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
