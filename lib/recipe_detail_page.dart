import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';

class RecipeDetailPage extends StatelessWidget {
  final Map<String, dynamic> recipe;
  final int familySize;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
    required this.familySize,
  });

  @override
  Widget build(BuildContext context) {
    final String name = recipe['name'] as String? ?? 'Unnamed Recipe';
    final String course = recipe['course'] as String? ?? 'meal';
    final String imagePath = recipe['image_path'] as String? ?? 'assets/images/default.jpg';
    final String tip = recipe['tip'] as String? ?? 'This dish is high in protein and low in carbs.';
    final String description = recipe['description'] as String? ?? '';
    final int kcalMin = recipe['kcal_min'] as int? ?? 0;
    final int cookTime = recipe['cook_time'] as int? ?? 0;

    final List<String> ingredients = (recipe['ingredients'] as String? ?? '')
        .split(';')
        .where((s) => s.trim().isNotEmpty)
        .toList();

    final List<String> instructions = (recipe['instructions'] as String? ?? '')
        .split(RegExp(r'[\.\n]'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFA0D8A7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA0D8A7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Recipe', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: Image.asset(
              imagePath,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/default.jpg',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(description, style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _iconText(Icons.timer, '$cookTime min'),
                        _iconText(Icons.local_fire_department, '$kcalMin cal'),
                        _iconText(Icons.group, '$familySize servings'),
                      ],
                    ),
                    const Divider(height: 32),
                    Text('Ingredients (for $familySize people)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ...ingredients.map((i) {
                      final scaled = _scaleIngredientAmount(i.trim(), familySize);
                      return Row(
                        children: [
                          const Text('• ', style: TextStyle(fontSize: 18)),
                          Expanded(child: Text(scaled)),
                        ],
                      );
                    }),
                    const SizedBox(height: 20),
                    const Text('Cooking Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ...instructions.map((step) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• ${step.trim()}'),
                        )),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () async {
                          final today = DateTime.now();
                          final date = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
                          final int recipeId = recipe['id'] as int? ?? -1;

                          if (recipeId == -1) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Failed to log recipe: ID not found')),
                            );
                            return;
                          }

                          await DatabaseHelper.instance.logMeal(
                            date: date,
                            course: course,
                            recipeId: recipeId,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$name logged for $course!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            Navigator.pop(context, true); // ✅ Return with signal to refresh
                          }
                        },
                        child: const Text('Log It!', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7FAD9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb, color: Colors.green),
                          const SizedBox(width: 10),
                          Expanded(child: Text(tip, style: const TextStyle(fontSize: 14))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconText(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  String _scaleIngredientAmount(String ingredient, int multiplier) {
    final regex = RegExp(r'^(\d*\.?\d+)\s+(.*)$');
    final match = regex.firstMatch(ingredient);

    if (match != null) {
      final double? amount = double.tryParse(match.group(1)!);
      final String rest = match.group(2)!;

      if (amount != null) {
        final scaled = (amount * multiplier).toStringAsFixed(amount % 1 == 0 ? 0 : 1);
        return '$scaled $rest';
      }
    }

    return ingredient;
  }
}
