import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class HydrationTrackerScreen extends StatefulWidget {
  const HydrationTrackerScreen({super.key});

  @override
  State<HydrationTrackerScreen> createState() => _HydrationTrackerScreenState();
}

class _HydrationTrackerScreenState extends State<HydrationTrackerScreen> {
  final TextEditingController _customAmountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Hydration Tracker',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.green, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.green, size: 22),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, 
              '/home', 
              (route) => false,
            ),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  _buildGoalSummary(appState),
                  const SizedBox(height: 32),
                  _buildQuickAddButtons(appState),
                  const SizedBox(height: 32),
                  _buildCustomAddSection(appState),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGoalSummary(AppState appState) {
    final progress = (appState.waterMlToday / appState.dailyHydrationMl).clamp(0.0, 1.0);
    
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.08)),
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Today\'s Progress',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Water amount display
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${appState.waterMlToday}',
                style: const TextStyle(
                  fontWeight: FontWeight.w300,
                  fontSize: 48,
                  color: Colors.black,
                  height: 1.0,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ml',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Target amount
          Text(
            'of ${appState.dailyHydrationMl} ml daily goal',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Progress bar with percentage
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: Colors.grey[200],
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddButtons(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flash_on_outlined,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Quick Add',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick add buttons
          Row(
            children: [
              Expanded(
                child: _buildQuickAddButton('250ml', 250, appState),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAddButton('500ml', 500, appState),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAddButton('750ml', 750, appState),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddButton(String label, int amount, AppState appState) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _addWater(appState, amount),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAddSection(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              const Text(
                'Custom Amount',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Input field and button
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1,
                    ),
                  ),
                  child: TextFormField(
                    controller: _customAmountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Amount (ml)',
                      labelStyle: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      prefixIcon: Icon(
                        Icons.water_drop_outlined,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _addCustomWater(appState),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Center(
                        child: Text(
                          'Add',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addWater(AppState appState, int amount) {
    final currentWater = appState.waterMlToday;
    final dailyGoal = appState.dailyHydrationMl;
    final totalAfterAdd = currentWater + amount;
    
    // Check if goal is already reached
    if (currentWater >= dailyGoal) {
      _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
      return;
    }
    
    // Check if adding this amount would exceed the goal
    if (totalAfterAdd > dailyGoal) {
      // Only add up to the goal
      final remainingAmount = dailyGoal - currentWater;
      if (remainingAmount > 0) {
        appState.addWater(remainingAmount);
        _showGoalReachedAlert('Hydration', dailyGoal, dailyGoal);
      } else {
        _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
      }
      return;
    }
    
    // Normal addition
    appState.addWater(amount);
    
    // Check if goal is reached after adding
    if (totalAfterAdd >= dailyGoal) {
      _showGoalReachedAlert('Hydration', dailyGoal, totalAfterAdd);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${amount}ml water!'),
          backgroundColor: const Color(0xFF1565C0),
        ),
      );
    }
  }

  void _addCustomWater(AppState appState) {
    final amount = int.tryParse(_customAmountController.text);
    if (amount != null && amount > 0) {
      final currentWater = appState.waterMlToday;
      final dailyGoal = appState.dailyHydrationMl;
      final totalAfterAdd = currentWater + amount;
      
      // Check if goal is already reached
      if (currentWater >= dailyGoal) {
        _customAmountController.clear();
        _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
        return;
      }
      
      // Check if adding this amount would exceed the goal
      if (totalAfterAdd > dailyGoal) {
        // Only add up to the goal
        final remainingAmount = dailyGoal - currentWater;
        if (remainingAmount > 0) {
          appState.addWater(remainingAmount);
          _customAmountController.clear();
          _showGoalReachedAlert('Hydration', dailyGoal, dailyGoal);
        } else {
          _customAmountController.clear();
          _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
        }
        return;
      }
      
      // Normal addition
      appState.addWater(amount);
      _customAmountController.clear();
      
      // Check if goal is reached after adding
      if (totalAfterAdd >= dailyGoal) {
        _showGoalReachedAlert('Hydration', dailyGoal, totalAfterAdd);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added ${amount}ml water!'),
            backgroundColor: const Color(0xFF1565C0),
          ),
        );
      }
    }
  }

  void _showGoalReachedAlert(String type, int goal, int current) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF2E7D32),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$type Goal Achieved!',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Congratulations! You have reached your daily $type goal.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Target:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      type == 'Hydration' ? '$goal ml' : '$goal kcal',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      type == 'Hydration' ? '$current ml' : '$current kcal',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Great!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Modal version for use from nutrition progress screen
class HydrationTrackerModal extends StatefulWidget {
  final AppState appState;

  const HydrationTrackerModal({super.key, required this.appState});

  @override
  State<HydrationTrackerModal> createState() => _HydrationTrackerModalState();
}

class _HydrationTrackerModalState extends State<HydrationTrackerModal> {
  final TextEditingController _customAmountController = TextEditingController();

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Water',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.black),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildQuickAddButtons(widget.appState),
                  const SizedBox(height: 24),
                  _buildCustomAddSection(widget.appState),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddButtons(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Add',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        // Quick add buttons
        Row(
          children: [
            Expanded(
              child: _buildQuickAddButton('250ml', 250, appState),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickAddButton('500ml', 500, appState),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickAddButton('750ml', 750, appState),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAddButton(String label, int amount, AppState appState) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: () => _addWater(appState, amount),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAddSection(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Custom Amount',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        // Input field and button
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.black,
                    width: 1,
                  ),
                ),
                child: TextFormField(
                  controller: _customAmountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Amount (ml)',
                    labelStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    prefixIcon: Icon(
                      Icons.water_drop_outlined,
                      color: Colors.grey[600],
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () => _addCustomWater(appState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Add',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _addWater(AppState appState, int amount) {
    final currentWater = widget.appState.waterMlToday;
    final dailyGoal = widget.appState.dailyHydrationMl;
    final totalAfterAdd = currentWater + amount;
    
    // Check if goal is already reached
    if (currentWater >= dailyGoal) {
      _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
      return;
    }
    
    // Check if adding this amount would exceed the goal
    if (totalAfterAdd > dailyGoal) {
      // Only add up to the goal
      final remainingAmount = dailyGoal - currentWater;
      if (remainingAmount > 0) {
        widget.appState.addWater(remainingAmount);
        _showGoalReachedAlert('Hydration', dailyGoal, dailyGoal);
      } else {
        _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
      }
      return;
    }
    
    // Normal addition
    widget.appState.addWater(amount);
    
    // Check if goal is reached after adding
    if (totalAfterAdd >= dailyGoal) {
      _showGoalReachedAlert('Hydration', dailyGoal, totalAfterAdd);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${amount}ml water!'),
          backgroundColor: const Color(0xFF1565C0),
        ),
      );
    }
  }

  void _addCustomWater(AppState appState) {
    final amount = int.tryParse(_customAmountController.text);
    if (amount != null && amount > 0) {
      final currentWater = widget.appState.waterMlToday;
      final dailyGoal = widget.appState.dailyHydrationMl;
      final totalAfterAdd = currentWater + amount;
      
      // Check if goal is already reached
      if (currentWater >= dailyGoal) {
        _customAmountController.clear();
        _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
        return;
      }
      
      // Check if adding this amount would exceed the goal
      if (totalAfterAdd > dailyGoal) {
        // Only add up to the goal
        final remainingAmount = dailyGoal - currentWater;
        if (remainingAmount > 0) {
          widget.appState.addWater(remainingAmount);
          _customAmountController.clear();
          _showGoalReachedAlert('Hydration', dailyGoal, dailyGoal);
        } else {
          _customAmountController.clear();
          _showGoalReachedAlert('Hydration', dailyGoal, currentWater);
        }
        return;
      }
      
      // Normal addition
      widget.appState.addWater(amount);
      _customAmountController.clear();
      
      // Check if goal is reached after adding
      if (totalAfterAdd >= dailyGoal) {
        _showGoalReachedAlert('Hydration', dailyGoal, totalAfterAdd);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added ${amount}ml water!'),
            backgroundColor: const Color(0xFF1565C0),
          ),
        );
      }
    }
  }

  void _showGoalReachedAlert(String type, int goal, int current) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF2E7D32),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$type Goal Achieved!',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Congratulations! You have reached your daily $type goal.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Target:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      type == 'Hydration' ? '$goal ml' : '$goal kcal',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      type == 'Hydration' ? '$current ml' : '$current kcal',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Great!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}