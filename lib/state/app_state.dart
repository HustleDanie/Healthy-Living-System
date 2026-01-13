import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/sync_service.dart';

class FoodEntry {
  final String id;
  final String name;
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;
  final String imagePath;
  final DateTime date;

  FoodEntry({
    required this.id,
    required this.name,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.imagePath,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'kcal': kcal,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
    };
  }

  factory FoodEntry.fromJson(Map<String, dynamic> json) {
    return FoodEntry(
      id: json['id'],
      name: json['name'],
      kcal: json['kcal'],
      protein: json['protein'],
      carbs: json['carbs'],
      fat: json['fat'],
      imagePath: json['imagePath'],
      date: DateTime.parse(json['date']),
    );
  }
}

class AppState extends ChangeNotifier {
  // Fitness-related state
  Map<String, List<String>> _weeklyWorkoutPlan = {};
  Map<String, String> _scheduleTitles = {};
  Map<String, bool> _workoutDoneByDate = {};
  Map<String, String> _dailyRoutines = {};
  int _workoutsDoneThisWeek = 0;
  
  // Sleep-related state
  Map<String, double> _sleepByDate = {};
  double _dailySleepRequirement = 8.0;
  
  // Nutrition-related state
  List<FoodEntry> _todayFoods = [];
  int _waterMlToday = 0;
  int _dailyCalories = 2200;
  int _dailyHydrationMl = 2500;
  String _lastResetDate = '';
  
  // User preferences (from personalization)
  String _trainingType = 'General Health';
  String _level = 'Intermediate';
  int _timePerDayMins = 30;
  int _daysPerWeek = 4;
  String _equipment = 'Bodyweight';
  List<String> _fitnessFocus = ['Strength', 'Cardio'];
  
  // User profile
  String _userName = 'User';
  String _userEmail = 'user@example.com';
  String? _profilePicturePath;
  String _nationality = '';
  String _dateOfBirth = '';
  String _phoneNumber = '';
  String _address = '';
  
  // Nutrition personalization
  String _nutritionGoal = 'Maintain Weight';
  int _age = 25;
  String _gender = 'Female';
  double _height = 165.0; // cm
  double _weight = 60.0; // kg
  String _activityLevel = 'Moderate';
  
  // Reminder settings
  bool _sleepReminderEnabled = false;
  bool _fitnessReminderEnabled = false;
  bool _nutritionReminderEnabled = false;
  DateTime _lastAppUsage = DateTime.now();
  
  // Getters
  Map<String, List<String>> get weeklyWorkoutPlan => _weeklyWorkoutPlan;
  Map<String, String> get scheduleTitles => _scheduleTitles;
  Map<String, bool> get workoutDoneByDate => _workoutDoneByDate;
  int get workoutsDoneThisWeek => _workoutsDoneThisWeek;
  
  Map<String, double> get sleepByDate => _sleepByDate;
  double get dailySleepRequirement => _dailySleepRequirement;
  
  List<FoodEntry> get todayFoods {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _todayFoods;
  }
  
  int get waterMlToday {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _waterMlToday;
  }
  int get dailyCalories => _dailyCalories;
  int get dailyHydrationMl => _dailyHydrationMl;
  
  String get trainingType => _trainingType;
  String get level => _level;
  int get timePerDayMins => _timePerDayMins;
  int get daysPerWeek => _daysPerWeek;
  String get equipment => _equipment;
  List<String> get fitnessFocus => _fitnessFocus;
  
  // User profile getters
  String get userName => _userName;
  String get userEmail => _userEmail;
  String? get profilePicturePath => _profilePicturePath;
  String get nationality => _nationality;
  String get dateOfBirth => _dateOfBirth;
  String get phoneNumber => _phoneNumber;
  String get address => _address;
  
  // Nutrition personalization getters
  String get nutritionGoal => _nutritionGoal;
  int get age => _age;
  String get gender => _gender;
  double get height => _height;
  double get weight => _weight;
  String get activityLevel => _activityLevel;
  
  // Reminder getters
  bool get sleepReminderEnabled => _sleepReminderEnabled;
  bool get fitnessReminderEnabled => _fitnessReminderEnabled;
  bool get nutritionReminderEnabled => _nutritionReminderEnabled;
  DateTime get lastAppUsage => _lastAppUsage;
  
  // Helper getters
  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
  
  String get todayWeekday {
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[DateTime.now().weekday - 1];
  }
  
  // Methods
  void setWeeklyWorkoutPlan(Map<String, List<String>> plan) {
    _weeklyWorkoutPlan = Map<String, List<String>>.from(plan);
    _saveToPreferences();
    notifyListeners();
  }
  
  void setScheduleTitles(Map<String, String> titles) {
    _scheduleTitles = Map<String, String>.from(titles);
    _saveToPreferences();
    SyncService().syncFitnessData(this);
    notifyListeners();
  }
  
  void markWorkoutDoneForToday(bool done) {
    _workoutDoneByDate[todayKey] = done;
    _recomputeWorkoutsDoneThisWeek();
    _saveToPreferences();
    SyncService().syncFitnessData(this);
    notifyListeners();
  }
  
  void markWorkoutDone(String dateKey) {
    _workoutDoneByDate[dateKey] = true;
    _recomputeWorkoutsDoneThisWeek();
    _saveToPreferences();
    SyncService().syncFitnessData(this);
    notifyListeners();
  }
  
  void setDailyRoutine(String dateKey, String routine) {
    _dailyRoutines[dateKey] = routine;
    _saveToPreferences();
    SyncService().syncFitnessData(this);
    notifyListeners();
  }
  
  String? getDailyRoutine(String dateKey) {
    return _dailyRoutines[dateKey];
  }
  
  void _recomputeWorkoutsDoneThisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    _workoutsDoneThisWeek = 0;
    
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      
      if (_workoutDoneByDate[dateKey] == true) {
        _workoutsDoneThisWeek++;
      }
    }
  }
  
  // User preferences setters
  void setTrainingType(String type) {
    _trainingType = type;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setLevel(String level) {
    _level = level;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setTimePerDayMins(int minutes) {
    _timePerDayMins = minutes;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setDaysPerWeek(int days) {
    _daysPerWeek = days;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setEquipment(String equipment) {
    _equipment = equipment;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setFitnessFocus(List<String> focus) {
    _fitnessFocus = List<String>.from(focus);
    _saveToPreferences();
    notifyListeners();
  }
  
  void setDailySleepRequirement(double hours) {
    _dailySleepRequirement = hours;
    _saveToPreferences();
    SyncService().syncSleepData(this);
    notifyListeners();
  }
  
  // User profile setters
  void setUserName(String name) {
    _userName = name;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setUserEmail(String email) {
    _userEmail = email;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setProfilePicturePath(String? path) {
    _profilePicturePath = path;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setNationality(String nationality) {
    _nationality = nationality;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setDateOfBirth(String dateOfBirth) {
    _dateOfBirth = dateOfBirth;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setPhoneNumber(String phoneNumber) {
    _phoneNumber = phoneNumber;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setAddress(String address) {
    _address = address;
    _saveToPreferences();
    notifyListeners();
  }
  
  // Nutrition personalization setters
  void setNutritionGoal(String goal) {
    _nutritionGoal = goal;
    _calculateDailyCalories(); // Recalculate calories based on new goal
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  void setAge(int age) {
    _age = age;
    _calculateDailyCalories(); // Recalculate calories based on new age
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  void setGender(String gender) {
    _gender = gender;
    _calculateDailyCalories(); // Recalculate calories based on new gender
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  void setHeight(double height) {
    _height = height;
    _calculateDailyCalories(); // Recalculate calories based on new height
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  void setWeight(double weight) {
    _weight = weight;
    _calculateDailyCalories(); // Recalculate calories based on new weight
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  void setActivityLevel(String level) {
    _activityLevel = level;
    _calculateDailyCalories(); // Recalculate calories based on new activity level
    _saveToPreferences();
    SyncService().syncAllDataToFirestore(this);
    notifyListeners();
  }
  
  // Reminder setters
  void setSleepReminderEnabled(bool enabled) {
    _sleepReminderEnabled = enabled;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setFitnessReminderEnabled(bool enabled) {
    _fitnessReminderEnabled = enabled;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setNutritionReminderEnabled(bool enabled) {
    _nutritionReminderEnabled = enabled;
    _saveToPreferences();
    notifyListeners();
  }
  
  void updateLastAppUsage() {
    _lastAppUsage = DateTime.now();
    _saveToPreferences();
    notifyListeners();
  }
  
  // Calculate daily calories based on user profile
  void _calculateDailyCalories() {
    // Using Harris-Benedict equation for BMR calculation
    double bmr;
    
    if (_gender.toLowerCase() == 'male') {
      bmr = 88.362 + (13.397 * _weight) + (4.799 * _height) - (5.677 * _age);
    } else {
      bmr = 447.593 + (9.247 * _weight) + (3.098 * _height) - (4.330 * _age);
    }
    
    // Activity level multipliers
    double activityMultiplier;
    switch (_activityLevel.toLowerCase()) {
      case 'sedentary':
        activityMultiplier = 1.2;
        break;
      case 'light':
        activityMultiplier = 1.375;
        break;
      case 'moderate':
        activityMultiplier = 1.55;
        break;
      case 'active':
        activityMultiplier = 1.725;
        break;
      case 'very active':
        activityMultiplier = 1.9;
        break;
      default:
        activityMultiplier = 1.55; // Default to moderate
    }
    
    double tdee = bmr * activityMultiplier;
    
    // Adjust based on nutrition goal
    switch (_nutritionGoal.toLowerCase()) {
      case 'lose weight':
        _dailyCalories = (tdee - 500).round(); // 500 calorie deficit
        break;
      case 'gain weight':
        _dailyCalories = (tdee + 500).round(); // 500 calorie surplus
        break;
      case 'maintain weight':
      default:
        _dailyCalories = tdee.round();
        break;
    }
    
    // Ensure minimum calories
    if (_dailyCalories < 1200) _dailyCalories = 1200;
    if (_dailyCalories > 4000) _dailyCalories = 4000;
  }
  
  // Sleep methods
  void logSleep(DateTime date, double hours) {
    _sleepByDate[_dateKey(date)] = hours;
    _saveToPreferences();
    SyncService().syncSleepData(this);
    notifyListeners();
  }
  
  // Set sleep data directly without triggering sync (used when loading from Firestore)
  void setSleepData(Map<String, double> sleepByDate) {
    _sleepByDate = Map<String, double>.from(sleepByDate);
    _saveToPreferences();
    notifyListeners();
  }
  
  bool isSleepSatisfied(DateTime date) {
    final hours = _sleepByDate[_dateKey(date)] ?? 0.0;
    return hours >= _dailySleepRequirement;
  }
  
  double avgSleepLast7Days() {
    final now = DateTime.now();
    double totalHours = 0.0;
    int daysWithData = 0;
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = _dateKey(date);
      final hours = _sleepByDate[dateKey];
      
      if (hours != null) {
        totalHours += hours;
        daysWithData++;
      }
    }
    
    return daysWithData > 0 ? totalHours / daysWithData : 0.0;
  }
  
  int getDaysSatisfiedLast7Days() {
    final now = DateTime.now();
    int satisfiedDays = 0;
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      if (isSleepSatisfied(date)) {
        satisfiedDays++;
      }
    }
    
    return satisfiedDays;
  }
  
  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
  
  // Check if new day and reset daily values
  void _checkAndResetDailyValues() {
    final currentDate = todayKey;
    
    // If it's a new day (after midnight), reset all daily progress
    if (_lastResetDate != currentDate) {
      // Reset nutrition data
      _todayFoods.clear();
      _waterMlToday = 0;
      
      // Note: Fitness and Sleep are already date-based (using todayKey),
      // so they automatically show the correct day's data. No need to reset them.
      // However, we ensure today's workout status is checked fresh
      // (isTodayWorkoutDone uses todayKey which changes at midnight)
      
      _lastResetDate = currentDate;
      _saveToPreferences();
      notifyListeners();
    }
  }
  
  // Explicit method to check and reset daily values (can be called from anywhere)
  void checkAndResetIfNewDay() {
    _checkAndResetDailyValues();
  }

  // Nutrition methods
  void addFoodEntry(FoodEntry entry) {
    _checkAndResetDailyValues(); // Check for new day before adding
    _todayFoods.add(entry);
    _saveToPreferences();
    SyncService().syncNutritionData(this);
    notifyListeners();
  }
  
  void removeFoodEntry(String id) {
    _todayFoods.removeWhere((entry) => entry.id == id);
    _saveToPreferences();
    SyncService().syncNutritionData(this);
    notifyListeners();
  }
  
  void addWater(int ml) {
    _checkAndResetDailyValues(); // Check for new day before adding
    _waterMlToday += ml;
    _saveToPreferences();
    SyncService().syncNutritionData(this);
    notifyListeners();
  }
  
  void resetTodayWater() {
    _waterMlToday = 0;
    _saveToPreferences();
    notifyListeners();
  }
  
  // Set today's foods directly (used when loading from Firestore)
  void setTodayFoods(List<FoodEntry> foods) {
    _checkAndResetDailyValues();
    _todayFoods = List.from(foods);
    _saveToPreferences();
    notifyListeners();
  }
  
  // Set today's water directly (used when loading from Firestore)
  void setTodayWater(int ml) {
    _checkAndResetDailyValues();
    _waterMlToday = ml;
    _saveToPreferences();
    notifyListeners();
  }
  
  int get caloriesToday {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _todayFoods.fold(0, (sum, entry) => sum + entry.kcal);
  }
  
  int get proteinToday {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _todayFoods.fold(0, (sum, entry) => sum + entry.protein);
  }
  
  int get carbsToday {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _todayFoods.fold(0, (sum, entry) => sum + entry.carbs);
  }
  
  int get fatToday {
    _checkAndResetDailyValues(); // Check for new day when accessing
    return _todayFoods.fold(0, (sum, entry) => sum + entry.fat);
  }
  
  Map<String, dynamic> get todayNutritionSummary {
    return {
      'calories': caloriesToday,
      'protein': proteinToday,
      'carbs': carbsToday,
      'fat': fatToday,
      'water': _waterMlToday,
      'goal': _nutritionGoal,
      'targetCalories': _dailyCalories,
      'targetWater': _dailyHydrationMl,
      'mealsLogged': _todayFoods.length,
      'foodEntries': _todayFoods.map((e) => {
        'name': e.name,
        'calories': e.kcal,
        'protein': e.protein,
        'carbs': e.carbs,
        'fat': e.fat,
        'time': e.date.toIso8601String(),
      }).toList(),
    };
  }

  // Get meal distribution for today
  Map<String, int> get todayMealDistribution {
    // Group meals by time of day
    int breakfast = 0;
    int lunch = 0;
    int dinner = 0;
    int snacks = 0;
    
    for (final food in _todayFoods) {
      final mealHour = food.date.hour;
      if (mealHour >= 5 && mealHour < 11) {
        breakfast += food.kcal;
      } else if (mealHour >= 11 && mealHour < 16) {
        lunch += food.kcal;
      } else if (mealHour >= 16 && mealHour < 21) {
        dinner += food.kcal;
      } else {
        snacks += food.kcal;
      }
    }
    
    return {
      'breakfast': breakfast,
      'lunch': lunch,
      'dinner': dinner,
      'snacks': snacks,
    };
  }

  // Get weekly nutrition trends
  Map<String, dynamic> get weeklyNutritionTrends {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    int totalCalories = 0;
    int totalWater = 0;
    int totalMeals = 0;
    int daysWithData = 0;
    
    // Calculate trends for the past 7 days
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      
      // Count meals for this day
      final dayMeals = _todayFoods.where((food) => 
        food.date.year == date.year && 
        food.date.month == date.month && 
        food.date.day == date.day
      ).toList();
      
      if (dayMeals.isNotEmpty) {
        totalMeals += dayMeals.length;
        totalCalories += dayMeals.fold(0, (sum, food) => sum + food.kcal);
        daysWithData++;
      }
      
      // Add water consumption (simplified - using today's water for demo)
      if (i == 6) { // Today
        totalWater += _waterMlToday;
      }
    }
    
    final avgCalories = daysWithData > 0 ? (totalCalories / daysWithData).round() : 0;
    final avgWater = daysWithData > 0 ? (totalWater / daysWithData).round() : 0;
    final goalAchievementRate = _dailyCalories > 0 ? 
      ((avgCalories / _dailyCalories) * 100).clamp(0.0, 100.0).round() : 0;
    
    return {
      'avgDailyCalories': avgCalories,
      'avgWaterIntake': avgWater,
      'mealsLoggedThisWeek': totalMeals,
      'goalAchievementRate': goalAchievementRate,
      'daysWithData': daysWithData,
    };
  }
  
  void setDailyCalories(int calories) {
    _dailyCalories = calories;
    _saveToPreferences();
    notifyListeners();
  }
  
  void setDailyHydrationMl(int ml) {
    _dailyHydrationMl = ml;
    _saveToPreferences();
    notifyListeners();
  }
  
  // Health Score Calculation Methods
  double calculateHealthScore() {
    // Check if there's any data logged at all
    final hasSleepData = _sleepByDate.isNotEmpty;
    final hasWorkoutData = _workoutDoneByDate.values.any((done) => done == true);
    final hasNutritionData = _todayFoods.isNotEmpty || _waterMlToday > 0;
    
    // For new accounts with no data, return 0
    if (!hasSleepData && !hasWorkoutData && !hasNutritionData) {
      return 0.0;
    }
    
    final sleepScore = calculateSleepScore();
    final fitnessScore = calculateFitnessScore();
    final nutritionScore = calculateNutritionScore();
    
    // Weighted average: Sleep 40%, Fitness 30%, Nutrition 30%
    final totalScore = (sleepScore * 0.4) + (fitnessScore * 0.3) + (nutritionScore * 0.3);
    
    // Additional penalty if user is completely inactive today (no activities logged)
    final isInactiveToday = !hasNutritionData && 
        (_sleepByDate[todayKey] == null || _sleepByDate[todayKey] == 0) &&
        (_workoutDoneByDate[todayKey] != true);
    
    if (isInactiveToday && (hasSleepData || hasWorkoutData || hasNutritionData)) {
      // User was previously active but not today - apply additional penalty
      final inactivityPenalty = 10.0; // 10% penalty for complete inactivity today
      return (totalScore - inactivityPenalty).clamp(0.0, 100.0);
    }
    
    return totalScore.clamp(0.0, 100.0);
  }
  
  double calculateSleepScore() {
    final now = DateTime.now();
    double totalScore = 0.0;
    int daysWithData = 0;
    int daysWithoutData = 0;
    
    // Calculate score for last 7 days
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = _dateKey(date);
      final hours = _sleepByDate[dateKey];
      
      if (hours != null && hours > 0) {
        daysWithData++;
        // Score based on how close to target sleep requirement
        final targetHours = _dailySleepRequirement;
        final ratio = hours / targetHours;
        
        if (ratio >= 1.0) {
          totalScore += 100.0; // Perfect score for meeting/exceeding target
        } else if (ratio >= 0.8) {
          totalScore += 80.0; // Good score for 80%+ of target
        } else if (ratio >= 0.6) {
          totalScore += 60.0; // Fair score for 60%+ of target
        } else {
          totalScore += 40.0; // Poor score for less than 60% of target
        }
      } else {
        // Day without sleep data - apply penalty
        daysWithoutData++;
        totalScore += 0.0; // No score for missing day
      }
    }
    
    // For new users with limited data, be more forgiving
    if (daysWithData == 0) {
      return 0.0;
    }
    
    // Calculate average score based on days with data (not total 7 days)
    final avgScore = totalScore / daysWithData;
    
    // Apply penalty for inactive days, but be more forgiving for new users
    // Only apply penalty if user has been tracking for multiple days
    double penalty = 0.0;
    if (daysWithData >= 3) {
      // Only penalize if user has been tracking for at least 3 days
      penalty = daysWithoutData * 3.0; // Reduced from 5% to 3% per inactive day
    }
    
    final finalScore = (avgScore - penalty).clamp(0.0, 100.0);
    
    return finalScore;
  }
  
  double calculateFitnessScore() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    int workoutsDone = 0;
    int targetWorkouts = _daysPerWeek;
    int daysWithoutWorkout = 0;
    
    // Count workouts done this week and days without workouts
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateKey = _dateKey(date);
      
      if (_workoutDoneByDate[dateKey] == true) {
        workoutsDone++;
      } else {
        daysWithoutWorkout++;
      }
    }
    
    // If no workouts done, return 0
    if (workoutsDone == 0) {
      return 0.0;
    }
    
    // Calculate score based on consistency
    if (targetWorkouts == 0) {
      // If no target set, give score based on workouts done (more forgiving)
      // For new users with 1 workout, give them a decent score
      if (workoutsDone == 1) {
        return 50.0; // Give new users a starting score
      }
      final baseScore = workoutsDone > 0 ? (workoutsDone * 25.0).clamp(0.0, 100.0) : 0.0;
      // Only apply penalty if user has been tracking for multiple days
      final penalty = workoutsDone >= 3 ? (daysWithoutWorkout * 5.0) : 0.0;
      return (baseScore - penalty).clamp(0.0, 100.0);
    }
    
    final ratio = workoutsDone / targetWorkouts;
    double baseScore;
    
    if (ratio >= 1.0) {
      baseScore = 100.0; // Perfect score for meeting/exceeding target
    } else if (ratio >= 0.8) {
      baseScore = 80.0; // Good score for 80%+ of target
    } else if (ratio >= 0.6) {
      baseScore = 60.0; // Fair score for 60%+ of target
    } else if (ratio >= 0.4) {
      baseScore = 40.0; // Poor score for 40%+ of target
    } else {
      baseScore = 20.0; // Very poor score for less than 40% of target
    }
    
    // Apply additional penalty for days without workouts beyond target
    // But be more forgiving for new users
    final excessInactiveDays = (daysWithoutWorkout - (7 - targetWorkouts)).clamp(0, 7);
    final penalty = workoutsDone >= 3 ? (excessInactiveDays * 5.0) : 0.0; // Only penalize if user has been tracking
    
    return (baseScore - penalty).clamp(0.0, 100.0);
  }
  
  double calculateNutritionScore() {
    final caloriesScore = _calculateCaloriesScore();
    final hydrationScore = _calculateHydrationScore();
    
    // Weighted average: Calories 70%, Hydration 30%
    return (caloriesScore * 0.7) + (hydrationScore * 0.3);
  }
  
  double _calculateCaloriesScore() {
    final currentCalories = caloriesToday;
    final targetCalories = _dailyCalories;
    
    if (targetCalories == 0) return 0.0;
    
    // If no calories logged today, apply penalty
    if (currentCalories == 0) {
      // Check if user has ever logged calories (to distinguish new users from inactive users)
      final hasHistoricalData = _todayFoods.isNotEmpty || 
          (_sleepByDate.isNotEmpty || _workoutDoneByDate.values.any((done) => done == true));
      
      if (hasHistoricalData) {
        // User has been active before but not logging today - apply penalty
        return 0.0; // No score for missing activity
      } else {
        // New user with no data yet
        return 0.0;
      }
    }
    
    final ratio = currentCalories / targetCalories;
    
    // Score based on how close to target (with some tolerance)
    if (ratio >= 0.9 && ratio <= 1.1) {
      return 100.0; // Perfect score for being within 10% of target
    } else if (ratio >= 0.8 && ratio <= 1.2) {
      return 80.0; // Good score for being within 20% of target
    } else if (ratio >= 0.7 && ratio <= 1.3) {
      return 60.0; // Fair score for being within 30% of target
    } else if (ratio >= 0.5 && ratio <= 1.5) {
      return 40.0; // Poor score for being within 50% of target
    } else {
      return 20.0; // Very poor score for being far from target
    }
  }
  
  double _calculateHydrationScore() {
    final currentHydration = _waterMlToday;
    final targetHydration = _dailyHydrationMl;
    
    if (targetHydration == 0) return 0.0;
    
    // If no water logged today, apply penalty
    if (currentHydration == 0) {
      // Check if user has ever logged water (to distinguish new users from inactive users)
      final hasHistoricalData = _todayFoods.isNotEmpty || 
          (_sleepByDate.isNotEmpty || _workoutDoneByDate.values.any((done) => done == true));
      
      if (hasHistoricalData) {
        // User has been active before but not logging today - apply penalty
        return 0.0; // No score for missing activity
      } else {
        // New user with no data yet
        return 0.0;
      }
    }
    
    final ratio = currentHydration / targetHydration;
    
    if (ratio >= 1.0) {
      return 100.0; // Perfect score for meeting/exceeding target
    } else if (ratio >= 0.8) {
      return 80.0; // Good score for 80%+ of target
    } else if (ratio >= 0.6) {
      return 60.0; // Fair score for 60%+ of target
    } else if (ratio >= 0.4) {
      return 40.0; // Poor score for 40%+ of target
    } else {
      return 20.0; // Very poor score for less than 40% of target
    }
  }
  
  String getHealthScoreStatus(double score) {
    if (score >= 90) return 'Excellent';
    if (score >= 80) return 'Great';
    if (score >= 70) return 'Good';
    if (score >= 60) return 'Fair';
    if (score >= 50) return 'Needs Improvement';
    return 'Poor';
  }
  
  Color getHealthScoreColor(double score) {
    if (score >= 90) return Colors.green;
    if (score >= 80) return Colors.lightGreen;
    if (score >= 70) return Colors.orange;
    if (score >= 60) return Colors.deepOrange;
    return Colors.red;
  }
  
  // Persistence methods
  Future<void> _saveToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save workout plan
      final planJson = jsonEncode(_weeklyWorkoutPlan);
      await prefs.setString('weeklyWorkoutPlan', planJson);
      
      // Save schedule titles
      final titlesJson = jsonEncode(_scheduleTitles);
      await prefs.setString('scheduleTitles', titlesJson);
      
      // Save workout done dates
      final doneJson = jsonEncode(_workoutDoneByDate);
      await prefs.setString('workoutDoneByDate', doneJson);
      
      // Save daily routines
      final routinesJson = jsonEncode(_dailyRoutines);
      await prefs.setString('dailyRoutines', routinesJson);
      
      // Save sleep data
      final sleepJson = jsonEncode(_sleepByDate);
      await prefs.setString('sleepByDate', sleepJson);
      await prefs.setDouble('dailySleepRequirement', _dailySleepRequirement);
      
      // Save nutrition data
      final foodsJson = jsonEncode(_todayFoods.map((e) => e.toJson()).toList());
      await prefs.setString('todayFoods', foodsJson);
      await prefs.setInt('waterMlToday', _waterMlToday);
      await prefs.setInt('dailyCalories', _dailyCalories);
      await prefs.setInt('dailyHydrationMl', _dailyHydrationMl);
      await prefs.setString('lastResetDate', _lastResetDate);
      
      // Save user profile
      await prefs.setString('userName', _userName);
      await prefs.setString('userEmail', _userEmail);
      if (_profilePicturePath != null) {
        await prefs.setString('profilePicturePath', _profilePicturePath!);
      }
      await prefs.setString('nationality', _nationality);
      await prefs.setString('dateOfBirth', _dateOfBirth);
      await prefs.setString('phoneNumber', _phoneNumber);
      await prefs.setString('address', _address);
      
      // Save user preferences
      await prefs.setString('trainingType', _trainingType);
      await prefs.setString('level', _level);
      await prefs.setInt('timePerDayMins', _timePerDayMins);
      await prefs.setInt('daysPerWeek', _daysPerWeek);
      await prefs.setString('equipment', _equipment);
      await prefs.setStringList('fitnessFocus', _fitnessFocus);
      
      // Save nutrition personalization
      await prefs.setString('nutritionGoal', _nutritionGoal);
      await prefs.setInt('age', _age);
      await prefs.setString('gender', _gender);
      await prefs.setDouble('height', _height);
      await prefs.setDouble('weight', _weight);
      await prefs.setString('activityLevel', _activityLevel);
      
      // Save reminder settings
      await prefs.setBool('sleepReminderEnabled', _sleepReminderEnabled);
      await prefs.setBool('fitnessReminderEnabled', _fitnessReminderEnabled);
      await prefs.setBool('nutritionReminderEnabled', _nutritionReminderEnabled);
      await prefs.setString('lastAppUsage', _lastAppUsage.toIso8601String());
      
    } catch (e) {
      debugPrint('Error saving to preferences: $e');
    }
  }
  
  Future<void> loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load workout plan
      final planJson = prefs.getString('weeklyWorkoutPlan');
      if (planJson != null) {
        final planData = jsonDecode(planJson) as Map<String, dynamic>;
        _weeklyWorkoutPlan = planData.map((key, value) => 
          MapEntry(key, List<String>.from(value)));
      }
      
      // Load schedule titles
      final titlesJson = prefs.getString('scheduleTitles');
      if (titlesJson != null) {
        final titlesData = jsonDecode(titlesJson) as Map<String, dynamic>;
        _scheduleTitles = titlesData.map((key, value) => 
          MapEntry(key, value as String));
      }
      
      // Load workout done dates
      final doneJson = prefs.getString('workoutDoneByDate');
      if (doneJson != null) {
        final doneData = jsonDecode(doneJson) as Map<String, dynamic>;
        _workoutDoneByDate = doneData.map((key, value) => 
          MapEntry(key, value as bool));
      }
      
      // Load daily routines
      final routinesJson = prefs.getString('dailyRoutines');
      if (routinesJson != null) {
        final routinesData = jsonDecode(routinesJson) as Map<String, dynamic>;
        _dailyRoutines = routinesData.map((key, value) => 
          MapEntry(key, value as String));
      }
      
      // Load sleep data
      final sleepJson = prefs.getString('sleepByDate');
      if (sleepJson != null) {
        final sleepData = jsonDecode(sleepJson) as Map<String, dynamic>;
        _sleepByDate = sleepData.map((key, value) => 
          MapEntry(key, (value as num).toDouble()));
      }
      _dailySleepRequirement = prefs.getDouble('dailySleepRequirement') ?? 8.0;
      
      // Load nutrition data
      final foodsJson = prefs.getString('todayFoods');
      if (foodsJson != null) {
        final foodsData = jsonDecode(foodsJson) as List<dynamic>;
        _todayFoods = foodsData.map((json) => FoodEntry.fromJson(json)).toList();
      }
      _waterMlToday = prefs.getInt('waterMlToday') ?? 0;
      _dailyCalories = prefs.getInt('dailyCalories') ?? 2200;
      _dailyHydrationMl = prefs.getInt('dailyHydrationMl') ?? 2500;
      _lastResetDate = prefs.getString('lastResetDate') ?? '';
      
      // Load user profile
      _userName = prefs.getString('userName') ?? 'User';
      _userEmail = prefs.getString('userEmail') ?? 'user@example.com';
      _profilePicturePath = prefs.getString('profilePicturePath');
      _nationality = prefs.getString('nationality') ?? '';
      _dateOfBirth = prefs.getString('dateOfBirth') ?? '';
      _phoneNumber = prefs.getString('phoneNumber') ?? '';
      _address = prefs.getString('address') ?? '';
      
      // Load user preferences
      _trainingType = prefs.getString('trainingType') ?? 'General Health';
      _level = prefs.getString('level') ?? 'Intermediate';
      _timePerDayMins = prefs.getInt('timePerDayMins') ?? 30;
      _daysPerWeek = prefs.getInt('daysPerWeek') ?? 4;
      _equipment = prefs.getString('equipment') ?? 'Bodyweight';
      _fitnessFocus = prefs.getStringList('fitnessFocus') ?? ['Strength', 'Cardio'];
      
      // Load nutrition personalization
      _nutritionGoal = prefs.getString('nutritionGoal') ?? 'Maintain Weight';
      _age = prefs.getInt('age') ?? 25;
      _gender = prefs.getString('gender') ?? 'Female';
      _height = prefs.getDouble('height') ?? 165.0;
      _weight = prefs.getDouble('weight') ?? 60.0;
      _activityLevel = prefs.getString('activityLevel') ?? 'Moderate';
      
      // Load reminder settings
      _sleepReminderEnabled = prefs.getBool('sleepReminderEnabled') ?? false;
      _fitnessReminderEnabled = prefs.getBool('fitnessReminderEnabled') ?? false;
      _nutritionReminderEnabled = prefs.getBool('nutritionReminderEnabled') ?? false;
      final lastAppUsageString = prefs.getString('lastAppUsage');
      if (lastAppUsageString != null) {
        try {
          _lastAppUsage = DateTime.parse(lastAppUsageString);
        } catch (e) {
          _lastAppUsage = DateTime.now();
        }
      } else {
        _lastAppUsage = DateTime.now();
      }
      
      // Recalculate daily calories based on loaded profile
      _calculateDailyCalories();
      
      _recomputeWorkoutsDoneThisWeek();
      notifyListeners();
      
    } catch (e) {
      debugPrint('Error loading from preferences: $e');
    }
  }
  
  // Clear all data for new sign-up
  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      // Reset all state variables to defaults
      _weeklyWorkoutPlan = {};
      _scheduleTitles = {};
      _workoutDoneByDate = {};
      _dailyRoutines = {};
      _workoutsDoneThisWeek = 0;
      
      _sleepByDate = {};
      _dailySleepRequirement = 8.0;
      
      _todayFoods = [];
      _waterMlToday = 0;
      _dailyCalories = 2200;
      _dailyHydrationMl = 2500;
      _lastResetDate = '';
      
      _trainingType = 'General Health';
      _level = 'Intermediate';
      _timePerDayMins = 30;
      _daysPerWeek = 4;
      _equipment = 'Bodyweight';
      _fitnessFocus = ['Strength', 'Cardio'];
      
      _userName = 'User';
      _userEmail = 'user@example.com';
      _profilePicturePath = null;
      _nationality = '';
      _dateOfBirth = '';
      _phoneNumber = '';
      _address = '';
      
      _nutritionGoal = 'Maintain Weight';
      _age = 25;
      _gender = 'Female';
      _height = 165.0;
      _weight = 60.0;
      _activityLevel = 'Moderate';
      
      _sleepReminderEnabled = false;
      _fitnessReminderEnabled = false;
      _nutritionReminderEnabled = false;
      _lastAppUsage = DateTime.now();
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing data: $e');
    }
  }
  
  // Check if today's workout is done
  bool get isTodayWorkoutDone => _workoutDoneByDate[todayKey] ?? false;
  
  // Get today's workout routine
  List<String> get todayWorkoutRoutine {
    final todayDay = todayWeekday;
    return _weeklyWorkoutPlan[todayDay] ?? ['Rest Day'];
  }
  
  // Check if today is a rest day
  bool get isTodayRestDay {
    final routine = todayWorkoutRoutine;
    return routine.length == 1 && routine.first == 'Rest Day';
  }
}
