import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class FitnessGoalScreen extends StatefulWidget {
  const FitnessGoalScreen({super.key});

  @override
  State<FitnessGoalScreen> createState() => _FitnessGoalScreenState();
}

class _FitnessGoalScreenState extends State<FitnessGoalScreen> {
  String _selectedTrainingType = 'Strength Training';
  String _selectedLevel = 'Beginner';
  String _selectedTimePerDay = '30';
  String _selectedDaysPerWeek = '3';
  String _selectedEquipment = 'Basic';

  @override
  void initState() {
    super.initState();
    // Initialize with current AppState values if available
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.trainingType.isNotEmpty) {
      _selectedTrainingType = appState.trainingType;
    }
    if (appState.level.isNotEmpty) {
      _selectedLevel = appState.level;
    }
    _selectedTimePerDay = appState.timePerDayMins.toString();
    _selectedDaysPerWeek = appState.daysPerWeek.toString();
    if (appState.equipment.isNotEmpty) {
      _selectedEquipment = appState.equipment;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Fitness Preferences',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              
              // Header
              Text(
                'Training Preferences',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us about your fitness preferences',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),

              // Training Type
              _buildDropdownField(
                label: 'Training Type',
                value: _selectedTrainingType,
                items: ['Strength Training', 'Cardio', 'HIIT', 'Yoga', 'Pilates', 'Mixed', 'Moderate'],
                onChanged: (value) {
                  setState(() {
                    _selectedTrainingType = value!;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              // Fitness Level
              _buildDropdownField(
                label: 'Fitness Level',
                value: _selectedLevel,
                items: ['Beginner', 'Intermediate', 'Advanced', 'Moderate'],
                onChanged: (value) {
                  setState(() {
                    _selectedLevel = value!;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              // Time and Days per Week (side by side)
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      label: 'Time (mins)',
                      value: _selectedTimePerDay,
                      items: ['15', '30', '45', '60', '90'],
                      onChanged: (value) {
                        setState(() {
                          _selectedTimePerDay = value!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdownField(
                      label: 'Days/Week',
                      value: _selectedDaysPerWeek,
                      items: ['2', '3', '4', '5', '6', '7'],
                      onChanged: (value) {
                        setState(() {
                          _selectedDaysPerWeek = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Available Equipment
              _buildDropdownField(
                label: 'Available Equipment',
                value: _selectedEquipment,
                items: ['Basic', 'Gym', 'Home Gym', 'No Equipment', 'Bodyweight', 'Full Gym'],
                onChanged: (value) {
                  setState(() {
                    _selectedEquipment = value!;
                  });
                },
              ),
              
              const SizedBox(height: 32),

              // Next Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    // Ensure the current value is in the items list
    final List<String> finalItems = List<String>.from(items);
    if (!finalItems.contains(value)) {
      finalItems.add(value);
      finalItems.sort((a, b) {
        // Try to sort numerically if possible, otherwise alphabetically
        final aNum = int.tryParse(a);
        final bNum = int.tryParse(b);
        if (aNum != null && bNum != null) {
          return aNum.compareTo(bNum);
        }
        return a.compareTo(b);
      });
    }
    
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.black, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
      items: finalItems.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  void _continue() {
    // Save all fitness preferences to AppState
    final appState = Provider.of<AppState>(context, listen: false);
    appState.setTrainingType(_selectedTrainingType);
    appState.setLevel(_selectedLevel);
    appState.setTimePerDayMins(int.parse(_selectedTimePerDay));
    appState.setDaysPerWeek(int.parse(_selectedDaysPerWeek));
    appState.setEquipment(_selectedEquipment);
    
    Navigator.pushNamed(context, '/pz_complete');
  }
}
