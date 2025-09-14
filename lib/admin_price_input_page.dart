import 'package:app1/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class AdminPriceInputPage extends StatefulWidget {
  const AdminPriceInputPage({super.key});

  @override
  State<AdminPriceInputPage> createState() => _AdminPriceInputPageState();
}

class _AdminPriceInputPageState extends State<AdminPriceInputPage> {
  DateTime selectedDate = DateTime.now();
  final Map<String, List<Map<String, dynamic>>> commodityData = {};
  final Map<String, bool> isEditing = {};
  final Map<String, bool> isSaved = {};

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() async {
    final defaultCategories = {
      'Local Commercial Rice': ['Premium', 'Regular Milled', 'Special', 'Well-milled'],
      'Lowland Vegetables': ['Ampalaya', 'Eggplant', 'Pechay Tagalog', 'Squash', 'String Beans', 'Tomato'],
      'Livestock and Poultry Products': [
        'Beef Brisket', 'Beef Rump', 'Chicken Egg, Brown Extra Large', 'Chicken Egg, Brown Large',
        'Chicken Egg, Brown Medium', 'Chicken Egg, White Extra Large', 'Chicken Egg, White Extra Small',
        'Chicken Egg, White Jumbo', 'Chicken Egg, White Large', 'Chicken Egg, White Medium',
        'Chicken Egg, White Pewee', 'Chicken Egg, White Small', 'Pork Belly, Liempo',
        'Pork Ham, Kasim', 'Whole Chicken'
      ],
      'Other Commodities': [
        'Coconut Oil - 350mL', 'Coconut Oil - 1L', 'Palm Oil - 1L', 'Palm Oil - 350mL',
        'Sugar Brown', 'Sugar Refined', 'Sugar Washed'
      ],
      'Corn': [
        'Grits, Feed Grade', 'White Glutinous', 'White Grits, Food Grade', 'Yellow Cracked, Feed Grade',
        'Yellow Grits, Food Grade', 'Yellow Sweet'
      ],
      'Fruits': ['Banana, Lakatan', 'Banana, Latundan', 'Calamansi', 'Mango, Carabao', 'Papaya'],
      'Highland Vegetables': [
        'Bell Pepper, Green', 'Bell Pepper, Red', 'Broccoli', 'Cabbage, Rare Ball',
        'Cabbage, Scorpio', 'Cabbage, Wonder Ball', 'Carrot', 'Chayote',
        'Habichuelas, Baguio Beans', 'Pechay, Baguio', 'White, Potato'
      ],
      'Spices': [
        'Chili Red', 'Garlic, Imported', 'Garlic, Native', 'Ginger',
        'Red Onion', 'Red Onion, Imported', 'White Onion', 'White Onion, Imported'
      ],
      'Imported Commercial Rice': ['Premium', 'Regular Milled', 'Special', 'Well-Milled'],
      'Fish': [
        'Alumahan', 'Bangus, Large', 'Bangus, Medium', 'Galunggong, Imported',
        'Galunggong, Local', 'Salmon Head', 'Squid', 'Tamban', 'Tilapia', 'Yellow-Fin Tuna, Tambakol'
      ]
    };

    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    commodityData.clear();
    isEditing.clear();
    isSaved.clear();

    for (var category in defaultCategories.entries) {
      final dbItems = await DatabaseHelper.instance.getPricesByCategoryAndDate(category.key, formattedDate);

      final existingItems = <String>{};
      final mappedDefaults = category.value.map((item) {
        final matched = dbItems.firstWhere(
          (i) => i['item_name'] == item,
          orElse: () => {'price': '', 'unit': ''},
        );
        existingItems.add(item);
        return {
          'item_name': item,
          'price': matched['price'] ?? '',
          'unit': matched['unit'] ?? '',
        };
      }).toList();

      final customItems = dbItems.where((i) => !existingItems.contains(i['item_name'])).map((i) {
        return {
          'item_name': i['item_name'],
          'price': i['price'] ?? '',
          'unit': i['unit'] ?? '',
        };
      }).toList();

      commodityData[category.key] = [...mappedDefaults, ...customItems];
      isSaved[category.key] = dbItems.isNotEmpty;
      isEditing[category.key] = false;
    }

    setState(() {});
  }

  void _saveCategory(String category) async {
    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    final items = commodityData[category]!;

    // 1. Save to local SQLite
    await DatabaseHelper.instance.deletePricesByCategoryAndDate(category, formattedDate);
    for (var item in items) {
      if ((item['item_name'] ?? '').trim().isNotEmpty &&
          item['price'] != '' &&
          item['unit'] != '') {
        await DatabaseHelper.instance.insertPrice({
          'date': formattedDate,
          'category': category,
          'item_name': item['item_name'],
          'unit': item['unit'],
          'price': item['price'],
        });
      }
    }

    // 2. Save to Firebase Firestore
    final firestore = FirebaseFirestore.instance;
    final batch = firestore.batch();
    final docRef = firestore.collection('market_prices');

    // Optional: delete previous entries for same date/category to avoid duplicates
    final existing = await docRef
        .where('date', isEqualTo: formattedDate)
        .where('category', isEqualTo: category)
        .get();

    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }

    for (var item in items) {
      if ((item['item_name'] ?? '').trim().isNotEmpty &&
          item['price'] != '' &&
          item['unit'] != '') {
        batch.set(docRef.doc(), {
          'date': formattedDate,
          'category': category,
          'item_name': item['item_name'],
          'unit': item['unit'],
          'price': item['price'],
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    }

    await batch.commit();

    // UI updates
    isSaved[category] = true;
    isEditing[category] = false;

    setState(() {});

    if (context.mounted) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved $category items for $formattedDate')),
      );
    }
  }


  void _addNewItem(String category) {
    setState(() {
      commodityData[category]?.add({
        'item_name': '',
        'price': '',
        'unit': '',
      });
      isEditing[category] = true;
    });
  }

  void _deleteItem(String category, int index) {
    setState(() {
      commodityData[category]?.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Price Table Entry'),
        backgroundColor: Colors.green[800],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12.0),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Date: $formattedDate'),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2026),
                  );
                  if (picked != null && picked != selectedDate) {
                    setState(() {
                      selectedDate = picked;
                    });
                    _initializeForm();
                  }
                },
                child: const Text('Pick Date'),
              )
            ],
          ),
          const SizedBox(height: 20),
          ...commodityData.entries.map((entry) {
            final category = entry.key;
            final items = entry.value;
            final editing = isEditing[category] ?? false;
            final saved = isSaved[category] ?? false;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        if (!editing)
                          TextButton.icon(
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit'),
                            onPressed: () => setState(() => isEditing[category] = true),
                          ),
                        if (editing)
                          TextButton.icon(
                            icon: const Icon(Icons.save),
                            label: const Text('Save'),
                            onPressed: () => _saveCategory(category),
                          ),
                        if (!editing && saved)
                          const Icon(Icons.lock, color: Colors.green),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Table(
                  border: TableBorder.all(color: Colors.grey.shade300),
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(2),
                    3: IntrinsicColumnWidth(),
                  },
                  children: [
                    const TableRow(
                      children: [
                        Padding(padding: EdgeInsets.all(8), child: Text('Item')),
                        Padding(padding: EdgeInsets.all(8), child: Text('Price')),
                        Padding(padding: EdgeInsets.all(8), child: Text('Unit')),
                        SizedBox(),
                      ],
                    ),
                    ...items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;

                      return TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: TextFormField(
                              enabled: editing,
                              initialValue: item['item_name'],
                              onChanged: (val) => item['item_name'] = val,
                              decoration: const InputDecoration(border: OutlineInputBorder()),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: TextFormField(
                              enabled: editing,
                              initialValue: item['price'],
                              onChanged: (val) => item['price'] = val,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(border: OutlineInputBorder()),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: TextFormField(
                              enabled: editing,
                              initialValue: item['unit'],
                              onChanged: (val) => item['unit'] = val,
                              decoration: const InputDecoration(border: OutlineInputBorder()),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: editing
                                ? IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteItem(category, i),
                                  )
                                : const SizedBox(),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                if (editing)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _addNewItem(category),
                      icon: const Icon(Icons.add),
                      label: const Text("Add New Item"),
                    ),
                  ),
                const Divider(thickness: 2),
              ],
            );
          })
        ],
      ),
    );
  }
}
