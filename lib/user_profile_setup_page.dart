import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'user_dashboard_page.dart';




class UserProfileSetupPage extends StatefulWidget {
  const UserProfileSetupPage({super.key});

  @override
  State<UserProfileSetupPage> createState() => _UserProfileSetupPageState();
}

class _UserProfileSetupPageState extends State<UserProfileSetupPage> {
  final PageController _pageController = PageController();
  int _currentSection = 0;

  // Form data
  final _nameController = TextEditingController();
  String _selectedGender = '';
  DateTime _selectedDate = DateTime.now();
  double _selectedHeight = 175.0;
  String _heightUnit = 'cm';
  double _selectedWeight = 85.0;
  String _weightUnit = 'kg';
  String _selectedBudget = '';
  int _familySize = 7;
  String _selectedCategory = '';
  String _selectedCondition = '';
  bool _showBudgetOptions = false;

  // Options
  final List<String> _simplifiedBudgetOptions = [
    '100-200',
    '200-300',
    '300-400',
    '400-500',
    '500-600',
  ];

  final Map<String, List<String>> _medicalConditions = {
    'Cardiovascular': ['Hypertension', 'Heart Disease', 'High Cholesterol'],
    'Diabetes': ['Type 1 Diabetes', 'Type 2 Diabetes', 'Prediabetes'],
    'Respiratory': ['Asthma', 'COPD', 'Sleep Apnea'],
    'Mental Health': ['Depression', 'Anxiety', 'Bipolar Disorder'],
    'Other': ['Arthritis', 'Kidney Disease', 'Liver Disease'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top section with back button and progress
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_currentSection > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E5E5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (_currentSection + 1) / 8,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF90C688),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${_currentSection + 1}/8',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentSection = index;
                  });
                },
                children: [
                  _buildNameSection(),
                  _buildGenderSection(),
                  _buildBirthdaySection(),
                  _buildHeightSection(),
                  _buildWeightSection(),
                  _buildBudgetSection(),
                  _buildFamilySizeSection(),
                  _buildMedicalConditionSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "What's your name?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _nameController,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Enter your full name',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF8F8F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF90C688), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              ),
            ),
          ),
          const Spacer(),
          _buildContinueButton(() {
            if (_nameController.text.trim().isNotEmpty) {
              _nextSection();
            } else {
              _showSnackBar('Please enter your name');
            }
          }),
        ],
      ),
    );
  }

  Widget _buildGenderSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "What's your gender?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Row(
            children: [
              Expanded(
                child: _buildGenderOptionWithIcon('Male', Icons.male),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGenderOptionWithIcon('Female', Icons.female),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGenderOption('Prefer not to say'),
          const Spacer(),
          _buildContinueButton(() {
            if (_selectedGender.isNotEmpty) {
              _nextSection();
            } else {
              _showSnackBar('Please select your gender');
            }
          }),
        ],
      ),
    );
  }

  Widget _buildBirthdaySection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "When's your birthday?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: CupertinoDatePicker(
              initialDateTime: _selectedDate,
              mode: CupertinoDatePickerMode.date,
              maximumDate: DateTime.now(),
              minimumDate: DateTime(1900),
              onDateTimeChanged: (DateTime newDate) {
                setState(() {
                  _selectedDate = newDate;
                });
              },
            ),
          ),
          const Spacer(),
          _buildContinueButton(() {
            _nextSection();
          }),
        ],
      ),
    );
  }

  Widget _buildHeightSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "How tall are you?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Unit selection buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUnitOption('cm', _heightUnit, (unit) {
                setState(() {
                  _heightUnit = unit;
                  _selectedHeight = unit == 'cm' ? 175 : 5.7;
                });
              }),
              const SizedBox(width: 16),
              _buildUnitOption('ft', _heightUnit, (unit) {
                setState(() {
                  _heightUnit = unit;
                  _selectedHeight = unit == 'cm' ? 175 : 5.7;
                });
              }),
            ],
          ),
          const SizedBox(height: 60),
          // Large height display
          Text(
            '${_selectedHeight.toStringAsFixed(1)} $_heightUnit',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 60),
          // Ruler-like slider
          SizedBox(
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ruler marks
                CustomPaint(
                  size: Size(MediaQuery.of(context).size.width - 48, 80),
                  painter: RulerPainter(
                    minValue: _heightUnit == 'cm' ? 100 : 3,
                    maxValue: _heightUnit == 'cm' ? 250 : 8,
                    currentValue: _selectedHeight,
                    unit: _heightUnit,
                  ),
                ),
                // Slider
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 6,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                      activeTrackColor: const Color(0xFF90C688),
                      inactiveTrackColor: const Color(0xFFE5E5E5),
                      thumbColor: const Color(0xFF90C688),
                      overlayColor: const Color(0xFF90C688).withOpacity(0.3),
                    ),
                    child: Slider(
                      value: _selectedHeight,
                      min: _heightUnit == 'cm' ? 100 : 3,
                      max: _heightUnit == 'cm' ? 250 : 8,
                      onChanged: (value) {
                        setState(() {
                          _selectedHeight = value;
                        });
                      },
                    ),
                  ),
                ),
                // Value display box
                Positioned(
                  bottom: 30,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF90C688),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_selectedHeight.toStringAsFixed(1)} $_heightUnit',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _buildContinueButton(() => _nextSection()),
        ],
      ),
    );
  }

  Widget _buildWeightSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "What's your current weight?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Unit selection buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUnitOption('kg', _weightUnit, (unit) {
                setState(() {
                  _weightUnit = unit;
                  _selectedWeight = unit == 'kg' ? 85 : 187;
                });
              }),
              const SizedBox(width: 16),
              _buildUnitOption('lb', _weightUnit, (unit) {
                setState(() {
                  _weightUnit = unit;
                  _selectedWeight = unit == 'kg' ? 85 : 187;
                });
              }),
            ],
          ),
          const SizedBox(height: 60),
          // Large weight display
          Text(
            '${_selectedWeight.toStringAsFixed(1)} $_weightUnit',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 60),
          // Ruler-like slider
          SizedBox(
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ruler marks
                CustomPaint(
                  size: Size(MediaQuery.of(context).size.width - 48, 80),
                  painter: RulerPainter(
                    minValue: _weightUnit == 'kg' ? 30 : 66,
                    maxValue: _weightUnit == 'kg' ? 200 : 440,
                    currentValue: _selectedWeight,
                    unit: _weightUnit,
                  ),
                ),
                // Slider
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 6,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                      activeTrackColor: const Color(0xFF90C688),
                      inactiveTrackColor: const Color(0xFFE5E5E5),
                      thumbColor: const Color(0xFF90C688),
                      overlayColor: const Color(0xFF90C688).withOpacity(0.3),
                    ),
                    child: Slider(
                      value: _selectedWeight,
                      min: _weightUnit == 'kg' ? 30 : 66,
                      max: _weightUnit == 'kg' ? 200 : 440,
                      onChanged: (value) {
                        setState(() {
                          _selectedWeight = value;
                        });
                      },
                    ),
                  ),
                ),
                // Value display box
                Positioned(
                  bottom: 30,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF90C688),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_selectedWeight.toStringAsFixed(1)} $_weightUnit',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _buildContinueButton(() => _nextSection()),
        ],
      ),
    );
  }

  Widget _buildBudgetSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "Select your preferred weekly budget.",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          
          // Main dropdown button
          GestureDetector(
            onTap: () {
              setState(() {
                _showBudgetOptions = !_showBudgetOptions;
              });
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF90C688), width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedBudget.isEmpty ? '100-200' : _selectedBudget,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF90C688),
                    ),
                  ),
                  Icon(
                    _showBudgetOptions ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF90C688),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Budget options list
          if (_showBudgetOptions)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: _simplifiedBudgetOptions.map((budget) {
                  final isSelected = budget == (_selectedBudget.isEmpty ? '100-200' : _selectedBudget);
                  final isFirst = budget == _simplifiedBudgetOptions.first;
                  final isLast = budget == _simplifiedBudgetOptions.last;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedBudget = budget;
                        _showBudgetOptions = false;
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF90C688),
                        borderRadius: BorderRadius.only(
                          topLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                          topRight: isFirst ? const Radius.circular(12) : Radius.zero,
                          bottomLeft: isLast ? const Radius.circular(12) : Radius.zero,
                          bottomRight: isLast ? const Radius.circular(12) : Radius.zero,
                        ),
                        border: isSelected 
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                      ),
                      child: Text(
                        budget,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          
          const Spacer(),
          _buildContinueButton(() {
            if (_selectedBudget.isEmpty) {
              setState(() {
                _selectedBudget = '100-200';
              });
            }
            _nextSection();
          }),
        ],
      ),
    );
  }

  Widget _buildFamilySizeSection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Spacer(),
          const Text(
            "How many pax are you in the family?",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          
          // Display section with input field and stepper
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Input field
                Container(
                  width: 150,
                  height: 50,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF90C688), width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$_familySize',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF90C688),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Stepper buttons
                Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_familySize < 20) _familySize++;
                        });
                      },
                      child: Container(
                        width: 40,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF90C688),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_familySize > 1) _familySize--;
                        });
                      },
                      child: Container(
                        width: 40,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF90C688),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.remove,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Number pad
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E8E8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final number = index + 1;
                final isSelected = number == _familySize;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _familySize = number;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF90C688) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$number',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const Spacer(),
          _buildContinueButton(() => _nextSection()),
        ],
      ),
    );
  }

Widget _buildMedicalConditionSection() {
  return Padding(
    padding: const EdgeInsets.all(24.0),
    child: Column(
      children: [
        const Spacer(),
        const Text(
          "Do you have any medical conditions?",
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 60),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // First dropdown - Category
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory.isEmpty ? null : _selectedCategory,
                    hint: const Text(
                      'Select Category',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    items: _medicalConditions.keys.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(
                          category,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                        _selectedCondition = '';
                      });
                    },
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey,
                    ),
                    isExpanded: true,
                    dropdownColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Second dropdown - Specific condition
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCondition.isEmpty ? null : _selectedCondition,
                    hint: const Text(
                      'Select specific Medical Condition',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                    items: _selectedCategory.isEmpty
                        ? []
                        : _medicalConditions[_selectedCategory]!.map((String condition) {
                            return DropdownMenuItem<String>(
                              value: condition,
                              child: Text(
                                condition,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            );
                          }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCondition = value!;
                      });
                    },
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey,
                    ),
                    isExpanded: true,
                    dropdownColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),

        // ✅ WORKING BUTTON THAT PASSES DATA TO USER DASHBOARD
        ElevatedButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => UserDashboardPage(
                  name: _nameController.text,
                  gender: _selectedGender,
                  birthday: _selectedDate,
                  height: _selectedHeight,
                  heightUnit: _heightUnit,
                  weight: _selectedWeight,
                  weightUnit: _weightUnit,
                  budgetRange: _selectedBudget,
                  familySize: _familySize,
                  medicalCondition: _selectedCondition,
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF90C688),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Continue',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildGenderOption(String gender) {
    final isSelected = _selectedGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = gender;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF90C688) : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF90C688) : const Color(0xFFE5E5E5),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            gender,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnitOption(String unit, String selectedUnit, Function(String) onSelect) {
    final isSelected = selectedUnit == unit;
    return GestureDetector(
      onTap: () => onSelect(unit),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black87 : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.black87 : const Color(0xFFE5E5E5),
            width: 1,
          ),
        ),
        child: Text(
          unit,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOptionWithIcon(String gender, IconData icon) {
    final isSelected = _selectedGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = gender;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF90C688) : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF90C688) : const Color(0xFFE5E5E5),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(height: 8),
            Text(
              gender,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _nextSection() {
    if (_currentSection < 7) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildContinueButton(VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF90C688),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }
}

class RulerPainter extends CustomPainter {
  final double minValue;
  final double maxValue;
  final double currentValue;
  final String unit;

  RulerPainter({
    required this.minValue,
    required this.maxValue,
    required this.currentValue,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 2;

    final highlightPaint = Paint()
      ..color = const Color(0xFF90C688)
      ..strokeWidth = 3;

    final textStyle = TextStyle(
      color: Colors.grey[600],
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Draw ruler marks
    int totalMarks = 21; // Number of marks to draw
    double spacing = size.width / (totalMarks - 1);
    
    for (int i = 0; i < totalMarks; i++) {
      double x = i * spacing;
      double markValue = minValue + (maxValue - minValue) * i / (totalMarks - 1);
      
      // Determine mark height based on value
      double markHeight;
      if (i % 5 == 0) {
        markHeight = 40; // Major marks
        // Draw value text for major marks
        if (i == 0 || i == totalMarks - 1 || i == totalMarks ~/ 2) {
          textPainter.text = TextSpan(
            text: '${markValue.round()}',
            style: textStyle,
          );
          textPainter.layout();
          textPainter.paint(
            canvas,
            Offset(x - textPainter.width / 2, size.height - 60),
          );
        }
      } else {
        markHeight = 20; // Minor marks
      }
      
      // Use highlight color for marks near current value
      Paint currentPaint = paint;
      if ((markValue - currentValue).abs() <= (maxValue - minValue) * 0.05) {
        currentPaint = highlightPaint;
      }
      
      canvas.drawLine(
        Offset(x, size.height - markHeight),
        Offset(x, size.height),
        currentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
