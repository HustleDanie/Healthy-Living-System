import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'state/app_state.dart';
import 'services/notification_service.dart';
import 'services/sync_service.dart';
import 'firebase_options.dart';

// Auth screens
import 'screens/auth/splash_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

// Dashboard screens
import 'screens/dashboard/dashboard_overview_screen.dart';
import 'screens/dashboard/health_score_screen.dart';

// Sleep screens
import 'screens/sleep/sleep_setup_screen.dart';
import 'screens/sleep/sleep_recommendation_screen.dart';
import 'screens/sleep/sleep_logging_screen.dart';
import 'screens/sleep/sleep_progress_screen.dart';
import 'screens/sleep/sleep_insights_screen.dart';

// Nutrition screens
import 'screens/nutrition/food_logging_screen.dart';
import 'screens/nutrition/manual_food_entry_screen.dart';
import 'screens/nutrition/nutrition_recommendation_screen.dart';
import 'screens/nutrition/hydration_tracker_screen.dart';
import 'screens/nutrition/nutrition_progress_screen.dart';
import 'screens/nutrition/nutrition_insights_screen.dart';

// Fitness screens
import 'screens/fitness/fitness_preference_screen.dart';
import 'screens/fitness/workout_plan_screen.dart';
import 'screens/fitness/workout_logging_screen.dart';
import 'screens/fitness/fitness_progress_screen.dart';
import 'screens/fitness/fitness_insights_screen.dart';
import 'screens/fitness/workout_day_screen.dart';


// Profile screens
import 'screens/profile/profile_screen.dart';
import 'screens/profile/settings_screen.dart';

// Shell
import 'screens/shell/main_shell.dart';

// Personalization screens
import 'screens/personalization/personalization_intro_screen.dart';
import 'screens/personalization/personalization_complete_screen.dart';
import 'screens/personalization/profile_metrics_screen.dart';
import 'screens/personalization/nutrition_goal_screen.dart';
import 'screens/personalization/sleep_duration_screen.dart';
import 'screens/personalization/fitness_goal_screen.dart';


void main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
    // Continue anyway - Firebase might not be configured yet
  }
  
  // Initialize flutter_dotenv
  try {
    print('🔄 Attempting to load .env file...');
    await dotenv.load(fileName: ".env");
    print('✅ .env file loaded successfully');
    print('🔍 Dotenv initialized: ${dotenv.isInitialized}');
    
    final apiKey = dotenv.env['OPENAI_API_KEY'];
    if (apiKey != null && apiKey.isNotEmpty) {
      print('✅ API Key found: ${apiKey.substring(0, 10)}...');
    } else {
      print('❌ API Key is empty or null');
      print('Available keys: ${dotenv.env.keys.toList()}');
    }
  } catch (e) {
    print('❌ Error loading .env file: $e');
    print('Make sure .env file exists in the project root with OPENAI_API_KEY');
    // Try to continue anyway
  }
  
  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  // Load AppState and update notifications
  final appState = AppState();
  await appState.loadFromPreferences();
  
  // Setup inactivity-based reminders
  await notificationService.setupInactivityReminders(
    sleepEnabled: appState.sleepReminderEnabled,
    fitnessEnabled: appState.fitnessReminderEnabled,
    nutritionEnabled: appState.nutritionReminderEnabled,
  );
  
  // Update last app usage on app start
  appState.updateLastAppUsage();
  
  // Load data from Firestore if user is authenticated
  // Firestore data takes precedence over local data
  try {
    final syncService = SyncService();
    if (syncService.isAuthenticated) {
      // Load all data from Firestore (this will overwrite local data with cloud data)
      await syncService.loadAllDataFromFirestore(appState);
      // Only sync local changes if they're newer (for now, just load from Firestore)
      // We'll sync changes when user makes modifications
      print('✅ Data loaded from Firestore - Firestore data takes precedence');
    }
  } catch (e) {
    print('⚠️ Firebase sync error (app will continue with local data): $e');
  }
  
  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: HealthyLivingApp(appState: appState),
    ),
  );
}

class HealthyLivingApp extends StatefulWidget {
  final AppState appState;
  
  const HealthyLivingApp({super.key, required this.appState});

  @override
  State<HealthyLivingApp> createState() => _HealthyLivingAppState();
}

class _HealthyLivingAppState extends State<HealthyLivingApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Check for new day when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.checkAndResetIfNewDay();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notificationService = NotificationService();
    
    if (state == AppLifecycleState.resumed) {
      // App came to foreground - check if it's a new day and reset if needed
      widget.appState.checkAndResetIfNewDay();
      // Update last usage
      widget.appState.updateLastAppUsage();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App went to background - check inactivity and send reminders if needed
      notificationService.checkInactivityReminders(
        sleepEnabled: widget.appState.sleepReminderEnabled,
        fitnessEnabled: widget.appState.fitnessReminderEnabled,
        nutritionEnabled: widget.appState.nutritionReminderEnabled,
        lastAppUsage: widget.appState.lastAppUsage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Healthy Living App',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF1565C0), // Dark blue
        scaffoldBackgroundColor: Colors.white,
        cardColor: Colors.white,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black),
          displayLarge: TextStyle(color: Colors.black),
          displayMedium: TextStyle(color: Colors.black),
          displaySmall: TextStyle(color: Colors.black),
          headlineMedium: TextStyle(color: Colors.black),
          headlineSmall: TextStyle(color: Colors.black),
          titleLarge: TextStyle(color: Colors.black),
          titleMedium: TextStyle(color: Colors.black),
          titleSmall: TextStyle(color: Colors.black),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0), // Dark blue
            foregroundColor: Colors.white,
          ),
        ),
      ),
      initialRoute: '/splash',
      routes: {
        // Auth
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),

        // Dashboard
        '/dashboard_overview': (context) => const DashboardOverviewScreen(),
        '/health_score': (context) => const HealthScoreScreen(),

        // Sleep (main entry points)
        '/sleep_setup': (context) => const SleepSetupScreen(),
        '/sleep_recommendation': (context) => const SleepRecommendationScreen(),
        '/sleep_logging': (context) => const SleepLoggingScreen(),
        '/sleep_progress': (context) => const SleepProgressScreen(),
        '/sleep_insights': (context) => const SleepInsightsScreen(),

        // Nutrition (main entry points)
        '/food_logging': (context) => const FoodCaptureScreen(),
        '/manual_food_entry': (context) => const ManualFoodEntryScreen(),
        '/nutrition_recommendation': (context) => const NutritionAnalysisScreen(),
        '/hydration_tracker': (context) => const HydrationTrackerScreen(),
        '/nutrition_progress': (context) => const NutritionProgressScreen(),
        '/nutrition_insights': (context) => const NutritionInsightsScreen(),

        // Fitness (main entry points)
        '/fitness_preference': (context) => const FitnessPreferenceScreen(),
        '/workout_plan': (context) => const WorkoutPlanScreen(),
        '/workout_logging': (context) => const WorkoutLoggingScreen(),
        '/fitness_progress': (context) => const FitnessProgressScreen(),
        '/fitness_insights': (context) => const FitnessInsightsScreen(),
        '/workout_day': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return WorkoutDayScreen(
            day: args?['day'] ?? 'Monday',
            exercises: args?['exercises'] ?? [],
            isRestDay: args?['isRestDay'] ?? false,
            isCompleted: args?['isCompleted'] ?? false,
            dayTitle: args?['dayTitle'],
          );
        },


        // Profile & Settings
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => const SettingsScreen(),

        // Main Shell (with bottom navigation)
        '/home': (context) => const MainShell(),

        // Convenience routes for direct tab access
        '/tab_nutrition': (context) => const MainShell(arguments: MainShellArguments(initialIndex: 1)),
        '/tab_fitness': (context) => const MainShell(arguments: MainShellArguments(initialIndex: 2)),
        '/tab_sleep': (context) => const MainShell(arguments: MainShellArguments(initialIndex: 3)),

        // Personalization routes
        '/pz_intro': (context) => const PersonalizationIntroScreen(),
        '/pz_complete': (context) => const PersonalizationCompleteScreen(),
        '/pz_profile_metrics': (context) => const ProfileMetricsScreen(),
        '/pz_nutrition_goal': (context) => const PzNutritionGoalScreen(),
        '/pz_sleep_duration': (context) => const SleepDurationScreen(),
        '/pz_fitness_goal': (context) => const FitnessGoalScreen(),

      },
    );
  }
}