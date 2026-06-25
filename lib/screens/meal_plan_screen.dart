// lib/screens/meal_plan_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meal_plan_provider.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<MealPlanProvider>().loadMealPlans());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Meal Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Clear Meal Plan'),
                  content: const Text('Remove all planned meals?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Clear All')),
                  ],
                ),
              );
              if (confirm == true && mounted) {
                context.read<MealPlanProvider>().clearAll();
              }
            },
          )
        ],
      ),
      body: Consumer<MealPlanProvider>(
        builder: (_, prov, __) {
          final plan = prov.weeklyPlan;
          if (prov.mealPlans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today,
                      size: 80,
                      color: theme.colorScheme.primary.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text('No meals planned yet'),
                  const SizedBox(height: 8),
                  const Text(
                      'Open a recipe and tap "Add to Meal Plan"',
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: prov.days.length,
            itemBuilder: (ctx, dayIndex) {
              final day = prov.days[dayIndex];
              final dayMeals = plan[day]!;
              final hasMeals =
                  dayMeals.values.any((m) => m != null);
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ExpansionTile(
                  initiallyExpanded: hasMeals,
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(day.substring(0, 2),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary)),
                  ),
                  title: Text(day,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: hasMeals
                      ? Text(
                          '${dayMeals.values.where((m) => m != null).length} meal(s) planned',
                          style: TextStyle(
                              color: theme.colorScheme.primary, fontSize: 12))
                      : const Text('No meals planned'),
                  children: prov.mealTypes.map((mealType) {
                    final meal = dayMeals[mealType];
                    return ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 24),
                      leading: Icon(
                        mealType == 'Breakfast'
                            ? Icons.wb_sunny
                            : mealType == 'Lunch'
                                ? Icons.sunny
                                : Icons.nights_stay,
                        color: mealType == 'Breakfast'
                            ? Colors.orange
                            : mealType == 'Lunch'
                                ? Colors.amber
                                : Colors.indigo,
                      ),
                      title: Text(mealType,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(meal?.recipeTitle ?? '—'),
                      trailing: meal != null
                          ? IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () =>
                                  prov.removeMeal(day, mealType),
                            )
                          : null,
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
