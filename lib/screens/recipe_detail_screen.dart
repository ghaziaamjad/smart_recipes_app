// lib/screens/recipe_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../providers/nutrition_provider.dart';
import '../providers/meal_plan_provider.dart';
import '../widgets/nutrition_chart.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionProvider>().fetchNutrition(widget.recipe.id);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipe = widget.recipe;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero Image App Bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 6)]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: recipe.image.isNotEmpty
                  ? Image.network(recipe.image, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          color: theme.colorScheme.primaryContainer,
                          child: const Icon(Icons.restaurant, size: 80)))
                  : Container(color: theme.colorScheme.primaryContainer),
            ),
            actions: [
              Consumer<RecipeProvider>(
                builder: (_, prov, __) => IconButton(
                  icon: Icon(prov.isFavorite(recipe.id)
                      ? Icons.favorite
                      : Icons.favorite_border),
                  color: Colors.red,
                  onPressed: () => prov.toggleFavorite(recipe),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Quick Stats Row ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                          Icons.timer, '${recipe.readyInMinutes} min', 'Time'),
                      _StatBadge(
                          Icons.people, '${recipe.servings}', 'Servings'),
                      _StatBadge(Icons.category, recipe.category, 'Category'),
                    ],
                  ),
                ),

                // ── Add to Meal Plan Button ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Add to Meal Plan'),
                    style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48)),
                    onPressed: () => _showMealPlanDialog(context, recipe),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Tabs ──────────────────────────────────────────────────────
                TabBar(
                  controller: _tabs,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Ingredients'),
                    Tab(text: 'Nutrition'),
                  ],
                ),
                SizedBox(
                  height: 600,
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      // Overview tab
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Text(recipe.summary.isNotEmpty
                            ? recipe.summary
                            : 'No description available.'),
                      ),

                      // Ingredients tab
                      recipe.ingredients.isEmpty
                          ? const Center(
                              child: Text('No ingredient data available'))
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: recipe.ingredients.length,
                              itemBuilder: (ctx, i) {
                                final ing = recipe.ingredients[i];
                                return ListTile(
                                  leading: const CircleAvatar(
                                      child: Icon(Icons.restaurant_menu,
                                          size: 18)),
                                  title: Text(ing.name),
                                  trailing: Text(
                                      '${ing.amount.toStringAsFixed(1)} ${ing.unit}'),
                                );
                              },
                            ),

                      // Nutrition tab
                      Consumer<NutritionProvider>(
                        builder: (_, prov, __) {
                          if (prov.isLoading) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          if (prov.state == NutritionLoadState.error) {
                            return Center(child: Text(prov.errorMessage));
                          }
                          if (prov.current == null) {
                            return const Center(
                                child: Text('No nutrition data'));
                          }
                          return NutritionChart(info: prov.current!);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMealPlanDialog(BuildContext context, Recipe recipe) {
    String? selectedDay;
    String? selectedMealType;

    showDialog(
      context: context,
      builder: (ctx) {
        final mealPlanProv = ctx.read<MealPlanProvider>();
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('Add to Meal Plan'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  hint: const Text('Select Day'),
                  value: selectedDay,
                  items: mealPlanProv.days
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedDay = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  hint: const Text('Select Meal Type'),
                  value: selectedMealType,
                  items: mealPlanProv.mealTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedMealType = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: selectedDay != null && selectedMealType != null
                    ? () async {
                        await mealPlanProv.addToMealPlan(
                          day: selectedDay!,
                          mealType: selectedMealType!,
                          recipeId: recipe.id,
                          recipeTitle: recipe.title,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Added to $selectedMealType on $selectedDay!')),
                          );
                        }
                      }
                    : null,
                child: const Text('Add'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatBadge(this.icon, this.value, this.label);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 6),
        Text(value,
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
