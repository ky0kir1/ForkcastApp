import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import 'search_recipes_page.dart';
import 'recipe_detail_page.dart';

class MealPlanningPage extends StatefulWidget {
  final String name;
  final String gender;
  final DateTime birthday;
  final double height;
  final String heightUnit;
  final double weight;
  final String weightUnit;
  final String budgetRange;
  final int familySize;
  final String medicalCondition;

  const MealPlanningPage({
    super.key,
    required this.name,
    required this.gender,
    required this.birthday,
    required this.height,
    required this.heightUnit,
    required this.weight,
    required this.weightUnit,
    required this.budgetRange,
    required this.familySize,
    required this.medicalCondition,
  });

  @override
  State<MealPlanningPage> createState() => _MealPlanningPageState();
}

class _MealPlanningPageState extends State<MealPlanningPage> {
  List<Map<String, dynamic>> _meals = [];

  @override
  void initState() {
    super.initState();
    _loadLoggedMeals();
  }

  Future<void> _loadLoggedMeals() async {
    final today = DateTime.now();
    final date = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final List<String> allCourses = ['breakfast', 'lunch', 'dinner', 'snack'];

    // Step 1: Check what's already logged
    final existingMeals = await DatabaseHelper.instance.getLoggedMeals(date);
    final existingCourses = existingMeals.map((meal) => meal['course']).toSet();

    // Step 2: Auto-log missing meals
    for (String course in allCourses) {
      if (!existingCourses.contains(course)) {
        final recipes = await DatabaseHelper.instance.getRecipesByCourse(course);
        if (recipes.isNotEmpty) {
          recipes.shuffle();
          final recipe = recipes.first;
          await DatabaseHelper.instance.logMeal(
            date: date,
            course: course,
            recipeId: recipe['id'],
          );
        }
      }
    }

    // Step 3: Reload all meals
    final allMeals = await DatabaseHelper.instance.getLoggedMeals(date);

    // Step 4: Sort by course order
    final sortedMeals = <Map<String, dynamic>>[];
    for (final course in allCourses) {
      final match = allMeals.firstWhere(
        (meal) => meal['course'] == course,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        sortedMeals.add(match);
      }
    }

    setState(() {
      _meals = sortedMeals;
    });
  }

  Future<void> _refreshCourse(String course) async {
    final allMeals = await DatabaseHelper.instance.getRecipesByCourse(course);
    if (allMeals.isNotEmpty) {
      allMeals.shuffle();
      final chosen = Map<String, dynamic>.from(allMeals.first);
      final today = DateTime.now();
      final date = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      await DatabaseHelper.instance.logMeal(date: date, course: course, recipeId: chosen['id']);
      _loadLoggedMeals();
    }
  }

  void _navigateToSearchPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchRecipesPage(familySize: widget.familySize),
      ),
    );
    _loadLoggedMeals();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GestureDetector(
        onTap: _navigateToSearchPage,
        child: AbsorbPointer(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search recipes...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDidYouKnowCard() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFDFFFD9),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Did you know?\nMalunggay (Moringa) contains 4x more calcium than milk and 7x more vitamin C than oranges!',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealPlanHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Today's Meal Plan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          TextButton(
            onPressed: () async {
              final List<String> courses = ['breakfast', 'lunch', 'dinner', 'snack'];
              for (final course in courses) {
                await _refreshCourse(course);
              }
            },
            child: const Text("Refresh all", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildMealList() {
    if (_meals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            "⚠️ No meals found.\nTry adjusting filters or check the seed data.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _meals.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final meal = _meals[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(meal['image_path'], width: 60, height: 60, fit: BoxFit.cover),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(meal['course'].toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.green),
                  onPressed: () => _refreshCourse(meal['course']),
                ),
              ],
            ),
            subtitle: Text('${meal['name']}\n${meal['kcal_min']} - ${meal['kcal_max']} kcals\n⏱ ${meal['cook_time']} min'),
            isThreeLine: true,
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.green),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeDetailPage(
                    recipe: meal,
                    familySize: widget.familySize,
                  ),
                ),
              );
              if (result == true) _loadLoggedMeals();
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.black54,
      currentIndex: 2,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Meal Plan'),
        BottomNavigationBarItem(icon: Icon(Icons.price_change), label: 'Market Price'),
      ],
      onTap: (index) {
        // TODO: Implement page navigation
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA0D8A7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA0D8A7),
        elevation: 0,
        title: const Text('Meal Planning'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildDidYouKnowCard(),
            _buildMealPlanHeader(),
            Expanded(child: _buildMealList()),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }
}
