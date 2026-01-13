import 'firebase_service.dart';
import '../state/app_state.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  bool _isSyncing = false;

  // Check if user is authenticated
  bool get isAuthenticated => _firebaseService.userId != null;

  // Sync all data to Firestore
  Future<void> syncAllDataToFirestore(AppState appState) async {
    if (!isAuthenticated || _isSyncing) return;

    try {
      _isSyncing = true;

      // Prepare all data
      final allData = {
        'userName': appState.userName,
        'email': appState.userEmail,
        'profile': {
          'age': appState.age,
          'gender': appState.gender,
          'nationality': appState.nationality,
          'dateOfBirth': appState.dateOfBirth,
          'phoneNumber': appState.phoneNumber,
          'address': appState.address,
          'profilePicturePath': appState.profilePicturePath,
        },
        'nutritionPreferences': {
          'goal': appState.nutritionGoal,
          'activityLevel': appState.activityLevel,
          'dailyCalories': appState.dailyCalories,
          'dailyHydrationMl': appState.dailyHydrationMl,
          'height': appState.height,
          'weight': appState.weight,
        },
        'fitnessPreferences': {
          'trainingType': appState.trainingType,
          'level': appState.level,
          'timePerDayMins': appState.timePerDayMins,
          'daysPerWeek': appState.daysPerWeek,
          'equipment': appState.equipment,
          'fitnessFocus': appState.fitnessFocus,
        },
        'reminders': {
          'sleepEnabled': appState.sleepReminderEnabled,
          'fitnessEnabled': appState.fitnessReminderEnabled,
          'nutritionEnabled': appState.nutritionReminderEnabled,
          'lastAppUsage': appState.lastAppUsage.toIso8601String(),
        },
        'fitness': {
          'weeklyWorkoutPlan': appState.weeklyWorkoutPlan,
          'scheduleTitles': appState.scheduleTitles,
          'workoutDoneByDate': appState.workoutDoneByDate,
        },
        'sleep': {
          'sleepByDate': appState.sleepByDate,
          'dailySleepRequirement': appState.dailySleepRequirement,
        },
      };

      // Sync to Firestore
      await _firebaseService.syncAllData(allData);

      // Sync nutrition data by date
      final todayKey = appState.todayKey;
      final todayFoods = appState.todayFoods;
      final waterMlToday = appState.waterMlToday;

      await _firebaseService.syncNutritionData(
        date: todayKey,
        foods: todayFoods.map((food) => food.toJson()).toList(),
        waterMl: waterMlToday,
      );

      print('✅ Data synced to Firestore successfully');
    } catch (e) {
      print('❌ Error syncing to Firestore: $e');
      // Don't throw - allow app to continue working offline
    } finally {
      _isSyncing = false;
    }
  }

  // Load all data from Firestore
  Future<void> loadAllDataFromFirestore(AppState appState) async {
    if (!isAuthenticated) return;

    try {
      final allData = await _firebaseService.getAllData();

      // Update user profile
      if (allData['userName'] != null) {
        appState.setUserName(allData['userName']);
      }
      if (allData['email'] != null) {
        appState.setUserEmail(allData['email']);
      }

      // Update profile details
      if (allData['profile'] != null) {
        final profile = allData['profile'] as Map<String, dynamic>;
        if (profile['age'] != null) appState.setAge(profile['age'] as int);
        if (profile['gender'] != null) appState.setGender(profile['gender'] as String);
        if (profile['nationality'] != null) appState.setNationality(profile['nationality'] as String);
        if (profile['dateOfBirth'] != null) appState.setDateOfBirth(profile['dateOfBirth'] as String);
        if (profile['phoneNumber'] != null) appState.setPhoneNumber(profile['phoneNumber'] as String);
        if (profile['address'] != null) appState.setAddress(profile['address'] as String);
        if (profile['profilePicturePath'] != null) {
          appState.setProfilePicturePath(profile['profilePicturePath'] as String);
        }
      }

      // Update nutrition preferences
      if (allData['nutritionPreferences'] != null) {
        final prefs = allData['nutritionPreferences'] as Map<String, dynamic>;
        if (prefs['goal'] != null) appState.setNutritionGoal(prefs['goal'] as String);
        if (prefs['activityLevel'] != null) appState.setActivityLevel(prefs['activityLevel'] as String);
        if (prefs['dailyCalories'] != null) appState.setDailyCalories(prefs['dailyCalories'] as int);
        if (prefs['dailyHydrationMl'] != null) appState.setDailyHydrationMl(prefs['dailyHydrationMl'] as int);
        if (prefs['height'] != null) appState.setHeight(prefs['height'] as double);
        if (prefs['weight'] != null) appState.setWeight(prefs['weight'] as double);
      }

      // Update fitness preferences
      if (allData['fitnessPreferences'] != null) {
        final prefs = allData['fitnessPreferences'] as Map<String, dynamic>;
        if (prefs['trainingType'] != null) appState.setTrainingType(prefs['trainingType'] as String);
        if (prefs['level'] != null) appState.setLevel(prefs['level'] as String);
        if (prefs['timePerDayMins'] != null) appState.setTimePerDayMins(prefs['timePerDayMins'] as int);
        if (prefs['daysPerWeek'] != null) appState.setDaysPerWeek(prefs['daysPerWeek'] as int);
        if (prefs['equipment'] != null) appState.setEquipment(prefs['equipment'] as String);
        if (prefs['fitnessFocus'] != null) {
          appState.setFitnessFocus(List<String>.from(prefs['fitnessFocus']));
        }
      }

      // Update reminders
      if (allData['reminders'] != null) {
        final reminders = allData['reminders'] as Map<String, dynamic>;
        if (reminders['sleepEnabled'] != null) {
          appState.setSleepReminderEnabled(reminders['sleepEnabled'] as bool);
        }
        if (reminders['fitnessEnabled'] != null) {
          appState.setFitnessReminderEnabled(reminders['fitnessEnabled'] as bool);
        }
        if (reminders['nutritionEnabled'] != null) {
          appState.setNutritionReminderEnabled(reminders['nutritionEnabled'] as bool);
        }
      }

      // Update fitness data
      if (allData['fitness'] != null) {
        final fitness = allData['fitness'] as Map<String, dynamic>;
        if (fitness['weeklyWorkoutPlan'] != null) {
          final plan = fitness['weeklyWorkoutPlan'] as Map<String, dynamic>;
          appState.setWeeklyWorkoutPlan(
            plan.map((key, value) => MapEntry(key, List<String>.from(value))),
          );
        }
        if (fitness['scheduleTitles'] != null) {
          final titles = fitness['scheduleTitles'] as Map<String, dynamic>;
          appState.setScheduleTitles(
            titles.map((key, value) => MapEntry(key, value as String)),
          );
        }
        if (fitness['workoutDoneByDate'] != null) {
          final done = fitness['workoutDoneByDate'] as Map<String, dynamic>;
          for (final entry in done.entries) {
            if (entry.value == true) {
              appState.markWorkoutDone(entry.key);
            }
          }
        }
      }

      // Update sleep data
      if (allData['sleep'] != null) {
        final sleep = allData['sleep'] as Map<String, dynamic>;
        if (sleep['dailySleepRequirement'] != null) {
          appState.setDailySleepRequirement(sleep['dailySleepRequirement'] as double);
        }
        if (sleep['sleepByDate'] != null) {
          final sleepData = sleep['sleepByDate'] as Map<String, dynamic>;
          // Convert to Map<String, double> for setSleepData
          final sleepByDate = <String, double>{};
          for (final entry in sleepData.entries) {
            if (entry.value is double || entry.value is int) {
              sleepByDate[entry.key] = (entry.value as num).toDouble();
            }
          }
          // Set all sleep data at once (without triggering sync)
          appState.setSleepData(sleepByDate);
        }
      }

      // Load all nutrition data (including historical)
      final allNutritionData = await _firebaseService.getAllNutritionData();
      
      // Load today's nutrition data (most important for current state)
      final todayKey = appState.todayKey;
      final todayNutritionData = allNutritionData[todayKey];
      
      if (todayNutritionData != null) {
        // Load foods from Firestore
        List<FoodEntry> foods = [];
        if (todayNutritionData['foods'] != null) {
          final foodsList = todayNutritionData['foods'] as List<dynamic>;
          for (final foodJson in foodsList) {
            try {
              final food = FoodEntry.fromJson(foodJson as Map<String, dynamic>);
              foods.add(food);
            } catch (e) {
              print('Error parsing food entry: $e');
            }
          }
        }
        // Set today's foods directly (without triggering sync)
        appState.setTodayFoods(foods);
        
        // Load water from Firestore
        if (todayNutritionData['waterMl'] != null) {
          final waterMl = todayNutritionData['waterMl'] as int;
          appState.setTodayWater(waterMl);
        }
      }
      
      // Note: Historical nutrition data is stored in Firestore by date
      // The AppState only tracks today's foods in _todayFoods
      // Historical data is preserved in Firestore and can be loaded when needed
      // For health score calculation, it uses today's data which is now properly loaded

      print('✅ Data loaded from Firestore successfully');
    } catch (e) {
      print('❌ Error loading from Firestore: $e');
      // Fall back to local storage if Firestore fails
    }
  }

  // Sync specific data type
  Future<void> syncNutritionData(AppState appState) async {
    if (!isAuthenticated) return;

    try {
      final todayKey = appState.todayKey;
      await _firebaseService.syncNutritionData(
        date: todayKey,
        foods: appState.todayFoods.map((food) => food.toJson()).toList(),
        waterMl: appState.waterMlToday,
      );
    } catch (e) {
      print('❌ Error syncing nutrition data: $e');
    }
  }

  Future<void> syncFitnessData(AppState appState) async {
    if (!isAuthenticated) return;

    try {
      await _firebaseService.syncFitnessData({
        'weeklyWorkoutPlan': appState.weeklyWorkoutPlan,
        'scheduleTitles': appState.scheduleTitles,
        'workoutDoneByDate': appState.workoutDoneByDate,
      });
    } catch (e) {
      print('❌ Error syncing fitness data: $e');
    }
  }

  Future<void> syncSleepData(AppState appState) async {
    if (!isAuthenticated) return;

    try {
      await _firebaseService.syncSleepData({
        'sleepByDate': appState.sleepByDate,
        'dailySleepRequirement': appState.dailySleepRequirement,
      });
    } catch (e) {
      print('❌ Error syncing sleep data: $e');
    }
  }
}
