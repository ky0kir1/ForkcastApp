import 'package:flutter/material.dart';
import 'dart:math';



class UserDashboardPage extends StatelessWidget {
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

  const UserDashboardPage({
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

  double get bmi {
    double heightMeters =
        heightUnit.toLowerCase() == 'cm' ? height / 100 : height;
    return weight / pow(heightMeters, 2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA0D8A7),
      appBar: AppBar(
        title: const Text('Dashboard Summary'),
        backgroundColor: const Color(0xFFA0D8A7),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileSummary(),
              const SizedBox(height: 16),
              _buildMealSummary(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSummary() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('User Profile',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Name: $name'),
            Text('Gender: $gender'),
            Text('Birthday: ${birthday.toLocal().toIso8601String().substring(0, 10)}'),
            Text('Height: $height $heightUnit'),
            Text('Weight: $weight $weightUnit'),
            Text('BMI: ${bmi.toStringAsFixed(1)}'),
            Text('Budget Range: $budgetRange'),
            Text('Family Size: $familySize'),
            Text('Medical Condition: $medicalCondition'),
          ],
        ),
      ),
    );
  }

  Widget _buildMealSummary() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Today\'s Meal Plan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('BREAKFAST: Oatmeal with banana - 160 kcals'),
            Text('LUNCH: Grilled fish with rice - 380 kcals'),
            Text('DINNER: Chicken tinola with vegetables - 300 kcals'),
            Text('SNACK: Saba banana - 110 kcals'),
          ],
        ),
      ),
    );
  }
}
