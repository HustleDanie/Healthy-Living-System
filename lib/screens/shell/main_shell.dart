import 'package:flutter/material.dart';
import '../dashboard/dashboard_overview_screen.dart';
import '../nutrition/nutrition_progress_screen.dart';
import '../fitness/fitness_progress_screen.dart';
import '../sleep/sleep_progress_screen.dart';

class MainShellArguments {
  final int initialIndex;
  
  const MainShellArguments({this.initialIndex = 0});
}

// Custom fancy icon widgets
class FancyIcon extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final Color primaryColor;
  final Color secondaryColor;
  final double size;

  const FancyIcon({
    super.key,
    required this.icon,
    required this.isSelected,
    required this.primaryColor,
    required this.secondaryColor,
    this.size = 26.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(isSelected ? 10.0 : 6.0),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF1565C0) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isSelected
            ? Border.all(
                color: const Color(0xFF1565C0),
                width: 1,
              )
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF1565C0).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: const Color(0xFF1565C0).withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Icon(
        icon,
        size: size,
        color: isSelected ? Colors.white : Colors.grey[600],
      ),
    );
  }
}

class DashboardFancyIcon extends StatelessWidget {
  final bool isSelected;

  const DashboardFancyIcon({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return FancyIcon(
      icon: Icons.analytics_outlined,
      isSelected: isSelected,
      primaryColor: const Color(0xFF1565C0),
      secondaryColor: Colors.grey[600]!,
    );
  }
}

class NutritionFancyIcon extends StatelessWidget {
  final bool isSelected;

  const NutritionFancyIcon({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return FancyIcon(
      icon: Icons.restaurant_menu,
      isSelected: isSelected,
      primaryColor: const Color(0xFF1565C0),
      secondaryColor: Colors.grey[600]!,
    );
  }
}

class FitnessFancyIcon extends StatelessWidget {
  final bool isSelected;

  const FitnessFancyIcon({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return FancyIcon(
      icon: Icons.fitness_center_outlined,
      isSelected: isSelected,
      primaryColor: const Color(0xFF1565C0),
      secondaryColor: Colors.grey[600]!,
    );
  }
}

class SleepFancyIcon extends StatelessWidget {
  final bool isSelected;

  const SleepFancyIcon({super.key, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return FancyIcon(
      icon: Icons.bed_outlined,
      isSelected: isSelected,
      primaryColor: const Color(0xFF1565C0),
      secondaryColor: Colors.grey[600]!,
    );
  }
}



class MainShell extends StatefulWidget {
  final MainShellArguments? arguments;
  
  const MainShell({super.key, this.arguments});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _hasInitialized = false;
  
  final List<Widget> _screens = [
    const DashboardOverviewScreen(),
    const NutritionProgressScreen(),
    const FitnessProgressScreen(),
    const SleepProgressScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      // Get initial index from widget arguments or route arguments
      final initialIndex = widget.arguments?.initialIndex ?? 
                          (ModalRoute.of(context)?.settings.arguments as MainShellArguments?)?.initialIndex ?? 0;
      // Ensure the index is within valid range
      _currentIndex = initialIndex.clamp(0, _screens.length - 1);
      _hasInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ensure _currentIndex is always valid
    final safeIndex = _currentIndex.clamp(0, _screens.length - 1);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: IndexedStack(
          index: safeIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
          currentIndex: safeIndex,
          onTap: (index) {
            if (index >= 0 && index < _screens.length) {
              setState(() {
                _currentIndex = index;
              });
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: DashboardFancyIcon(isSelected: _currentIndex == 0),
              activeIcon: DashboardFancyIcon(isSelected: true),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: NutritionFancyIcon(isSelected: _currentIndex == 1),
              activeIcon: NutritionFancyIcon(isSelected: true),
              label: 'Nutrition',
            ),
            BottomNavigationBarItem(
              icon: FitnessFancyIcon(isSelected: _currentIndex == 2),
              activeIcon: FitnessFancyIcon(isSelected: true),
              label: 'Fitness',
            ),
            BottomNavigationBarItem(
              icon: SleepFancyIcon(isSelected: _currentIndex == 3),
              activeIcon: SleepFancyIcon(isSelected: true),
              label: 'Sleep',
            ),
          ],
        ),
      ),
    );
  }
}
