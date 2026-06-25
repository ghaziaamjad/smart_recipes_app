// lib/widgets/nutrition_chart.dart
import 'package:flutter/material.dart';
import '../models/nutrition_model.dart';

class NutritionChart extends StatelessWidget {
  final NutritionInfo info;
  const NutritionChart({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final nutrients = [
      _NutrientData('Calories', info.calories, 2000, Colors.orange, 'kcal'),
      _NutrientData('Protein', info.protein, 50, Colors.blue, 'g'),
      _NutrientData('Carbs', info.carbohydrates, 300, Colors.green, 'g'),
      _NutrientData('Fat', info.fat, 65, Colors.red, 'g'),
      _NutrientData('Fiber', info.fiber, 25, Colors.teal, 'g'),
      _NutrientData('Sugar', info.sugar, 50, Colors.pink, 'g'),
      _NutrientData('Sodium', info.sodium, 2300, Colors.purple, 'mg'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nutritional Information',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Per serving · % of recommended daily intake',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
          const SizedBox(height: 16),
          // Summary cards
          Row(
            children: [
              _MacroCard('Calories',
                  '${info.calories.toStringAsFixed(0)} kcal', Colors.orange),
              const SizedBox(width: 8),
              _MacroCard(
                  'Protein', '${info.protein.toStringAsFixed(1)}g', Colors.blue),
              const SizedBox(width: 8),
              _MacroCard(
                  'Carbs', '${info.carbohydrates.toStringAsFixed(1)}g', Colors.green),
            ],
          ),
          const SizedBox(height: 20),
          // Progress bars
          ...nutrients.map((n) => _NutrientBar(data: n)),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: color, fontSize: 16)),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _NutrientData {
  final String name;
  final double value;
  final double dailyValue;
  final Color color;
  final String unit;
  _NutrientData(this.name, this.value, this.dailyValue, this.color, this.unit);
}

class _NutrientBar extends StatelessWidget {
  final _NutrientData data;
  const _NutrientBar({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final percent = (data.value / data.dailyValue).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(data.name,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                  '${data.value.toStringAsFixed(1)} ${data.unit} · ${(percent * 100).toStringAsFixed(0)}% DV',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: data.color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(data.color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
