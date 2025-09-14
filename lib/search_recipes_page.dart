import 'package:flutter/material.dart';
import '../helpers/database_helper.dart';
import 'recipe_detail_page.dart'; // ✅ Make sure this exists

class SearchRecipesPage extends StatefulWidget {
  final int familySize;

  const SearchRecipesPage({super.key, required this.familySize});

  @override
  State<SearchRecipesPage> createState() => _SearchRecipesPageState();
}

class _SearchRecipesPageState extends State<SearchRecipesPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;

  Future<void> _search(String keyword) async {
    setState(() => _loading = true);

    final db = await DatabaseHelper.instance.database;
    final result = await db.query(
      'recipes',
      where: 'LOWER(name) LIKE ? OR LOWER(tags) LIKE ?',
      whereArgs: ['%${keyword.toLowerCase()}%', '%${keyword.toLowerCase()}%'],
    );

    setState(() {
      _results = result;
      _loading = false;
    });
  }

  Widget _buildResultCard(Map<String, dynamic> recipe) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailPage(
              recipe: recipe,
               familySize: widget.familySize,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.asset(
                recipe['image_path'],
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    recipe['name'],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${recipe['kcal_min']}–${recipe['kcal_max']} kcal',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FFF4),
      appBar: AppBar(
        title: const Text("Search Recipes"),
        backgroundColor: const Color(0xFFA0D8A7),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: "Enter recipe or tag...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          if (!_loading && _results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text("No recipes found."),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                return _buildResultCard(_results[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
