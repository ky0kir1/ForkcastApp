import 'package:app1/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MarketPricePage extends StatefulWidget {
  const MarketPricePage({super.key});

  @override
  State<MarketPricePage> createState() => _MarketPricePageState();
}

class _MarketPricePageState extends State<MarketPricePage> {
  String? selectedCategory;
  DateTime selectedDate = DateTime.now();
  List<Map<String, dynamic>> dailyPrices = [];

  @override
  void initState() {
    super.initState();
    loadDataForDate();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      await loadDataForDate();
    }
  }

  Future<void> loadDataForDate() async {
    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    final result = await DatabaseHelper.instance.getPricesByDate(formattedDate);

    setState(() {
      dailyPrices = result;

      // Auto-select a valid category if none or invalid
      final available = result.map((e) => e['category'] as String).toSet().toList();
      if (available.isNotEmpty) {
        if (selectedCategory == null || !available.contains(selectedCategory)) {
          selectedCategory = available.first;
        }
      } else {
        selectedCategory = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

    final Set<String> availableCategories = {
      ...dailyPrices.map((item) => item['category'] as String),
    };

    final filteredItems = dailyPrices
        .where((item) => item['category'] == selectedCategory)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Prices'),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date Picker
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected Date: $formattedDate',
                  style: const TextStyle(fontSize: 16),
                ),
                ElevatedButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('Pick Date'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category Dropdown
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Select Category',
                border: OutlineInputBorder(),
              ),
              items: availableCategories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 24),

            // Item List
            Text(
              selectedCategory != null ? 'Items in $selectedCategory:' : 'No category selected.',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filteredItems.isEmpty
                  ? const Center(child: Text('No data available for this category.'))
                  : ListView.builder(
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(item['item_name']),
                            subtitle: Text('${item['price']} ${item['unit']}'),
                            leading: const Icon(Icons.shopping_basket),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
