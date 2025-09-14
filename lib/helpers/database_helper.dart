import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('meal_planning.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        course TEXT NOT NULL,
        kcal_min INTEGER,
        kcal_max INTEGER,
        tags TEXT,
        image_path TEXT,
        ingredients TEXT,
        instructions TEXT,
        cook_time INTEGER,
        description TEXT,
        tip TEXT
      )
    ''');

await db.execute('''
  CREATE TABLE meal_plan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL,
    course TEXT NOT NULL,
    recipe_id INTEGER,
    FOREIGN KEY(recipe_id) REFERENCES recipes(id),
    UNIQUE(date, course) ON CONFLICT REPLACE
  )
''');

  }

  Future<void> deleteAllRecipes() async {
    final db = await instance.database;
    await db.delete('recipes');
  }

  Future<void> resetAndSeedData() async {
    final db = await instance.database;
    await db.delete('meal_plan');
    await deleteAllRecipes();
    await seedData();
  }

  Future<void> seedData() async {
    final db = await instance.database;

    final List<Map<String, dynamic>> recipes = [
      {
        'name': 'Chicken Arroz Caldo',
        'course': 'breakfast',
        'kcal_min': 300,
        'kcal_max': 350,
        'tags': 'comfort_food,protein,immune_boost',
        'image_path': 'assets/images/arroz_caldo.jpg',
        'description': 'Ginger rice porridge with chicken.',
        'tip': 'Ideal for cold weather and sick days.',
        'ingredients': 'Chicken;Ginger;Garlic;Rice;Fish sauce;Egg;Scallions',
        'instructions': 'Sauté garlic and ginger. Add chicken and rice. Add water and simmer. Stir until porridge thickens. Serve with boiled egg and scallions.',
        'cook_time': 30,
      },
      {
        'name': 'Monggo Guisado',
        'course': 'lunch',
        'kcal_min': 200,
        'kcal_max': 250,
        'tags': 'fiber,protein,low_budget',
        'image_path': 'assets/images/monggo_guisado.jpeg',
        'description': 'A hearty mung bean stew with malunggay leaves.',
        'tip': 'Rich in iron and fiber, ideal for energy and digestion.',
        'ingredients': 'Mung beans;Garlic;Onion;Malunggay leaves;Tomato;Fish sauce',
        'instructions': 'Boil mung beans until soft. Sauté garlic, onion, and tomato. Add beans and simmer. Add malunggay. Serve hot.',
        'cook_time': 25,
      },
      {
        'name': 'Ginisang Ampalaya',
        'course': 'lunch',
        'kcal_min': 180,
        'kcal_max': 220,
        'tags': 'low_budget,diabetic_safe',
        'image_path': 'assets/images/ginisang_ampalaya.jpg',
        'description': 'Sautéed bitter gourd with eggs and tomatoes.',
        'tip': 'Helps control blood sugar. Best paired with rice.',
        'ingredients': 'Ampalaya;Eggs;Garlic;Onion;Tomato;Salt',
        'instructions': 'Slice and soak ampalaya. Sauté garlic, onion, and tomato. Add ampalaya and cook. Stir in beaten eggs. Serve.',
        'cook_time': 20,
      },
      {
        'name': 'Tinolang Manok',
        'course': 'dinner',
        'kcal_min': 250,
        'kcal_max': 300,
        'tags': 'protein,ginger_immune_boost',
        'image_path': 'assets/images/tinola.jpg',
        'description': 'Chicken soup with green papaya and malunggay.',
        'tip': 'Good source of protein and immune-boosting nutrients.',
        'ingredients': 'Chicken;Papaya;Ginger;Garlic;Onion;Malunggay;Fish sauce',
        'instructions': 'Sauté garlic, onion, and ginger. Add chicken and water. Simmer. Add papaya. Cook until soft. Add malunggay before serving.',
        'cook_time': 35,
      },
      {
        'name': 'Kamote Tops Salad',
        'course': 'dinner',
        'kcal_min': 70,
        'kcal_max': 100,
        'tags': 'fiber,diabetic_safe,vegetarian',
        'image_path': 'assets/images/kamote_tops.jpg',
        'description': 'Blanched kamote tops with tomato and onion.',
        'tip': 'Rich in antioxidants and vitamin C.',
        'ingredients': 'Kamote tops;Tomato;Onion;Vinegar;Salt',
        'instructions': 'Blanch kamote tops. Slice tomato and onion. Mix with vinegar and salt. Serve chilled.',
        'cook_time': 10,
      },
      {
        'name': 'Vegetable Lumpia',
        'course': 'snack',
        'kcal_min': 120,
        'kcal_max': 180,
        'tags': 'fiber,vegan,finger_food',
        'image_path': 'assets/images/lumpia.jpg',
        'description': 'Crispy spring rolls filled with vegetables.',
        'tip': 'A tasty way to enjoy your daily vegetables.',
        'ingredients': 'Cabbage;Carrots;Beans;Garlic;Onion;Lumpia wrapper',
        'instructions': 'Sauté all vegetables. Let cool. Wrap in lumpia wrappers. Fry until golden. Serve with vinegar dip.',
        'cook_time': 30,
      },
      {
        'name': 'Saging na Saba',
        'course': 'snack',
        'kcal_min': 100,
        'kcal_max': 150,
        'tags': 'natural_sugar,fiber',
        'image_path': 'assets/images/saba.jpg',
        'description': 'Boiled saba banana, rich in fiber and energy.',
        'tip': 'Great pre-workout snack for a natural energy boost.',
        'ingredients': 'Saba banana;Water',
        'instructions': 'Boil saba until soft. Serve warm or chilled.',
        'cook_time': 15,
      },
    ];

    for (final recipe in recipes) {
      await db.insert('recipes', recipe);
    }
  }

  Future<List<Map<String, dynamic>>> getRecipesByCourse(String course) async {
    final db = await instance.database;
    final results = await db.query(
      'recipes',
      where: 'course = ?',
      whereArgs: [course],
    );
    final mutableResults = results.toList();
    mutableResults.shuffle();
    return mutableResults;
  }

  Future<void> logMeal({
    required String date,
    required String course,
    required int recipeId,
  }) async {
    final db = await instance.database;
    await db.insert(
      'meal_plan',
      {
        'date': date,
        'course': course,
        'recipe_id': recipeId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getLoggedMeals(String date) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT recipes.*, meal_plan.course FROM meal_plan
      JOIN recipes ON meal_plan.recipe_id = recipes.id
      WHERE meal_plan.date = ?
    ''', [date]);
  }

  Future<List<Map<String, dynamic>>> searchRecipesByKeyword(String keyword) async {
    final db = await instance.database;
    final lowerKeyword = keyword.toLowerCase();

    final results = await db.query('recipes');

    return results.where((recipe) {
      final name = (recipe['name'] ?? '').toString().toLowerCase();
      final tags = (recipe['tags'] ?? '').toString().toLowerCase();

      final nameWords = name
          .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
          .split(RegExp(r'\s+'));

      final tagList = tags.split(',').map((tag) => tag.trim());

      return nameWords.contains(lowerKeyword) || tagList.contains(lowerKeyword);
    }).toList();
  }
}
