import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../shell/main_shell.dart';
import '../../state/app_state.dart';
import '../../services/sync_service.dart';

class PersonalizationCompleteScreen extends StatelessWidget {
  const PersonalizationCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Complete',
          style: GoogleFonts.poppins(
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
            children: [
              const SizedBox(height: 60),
              
              // Simple Check Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.check,
                  size: 40,
                  color: const Color(0xFF1565C0),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Title
              Text(
                'All Set!',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w300,
                  color: Colors.black,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Subtitle
              Text(
                'Your Healthy Living app is now personalized to you.',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Success Features
              _buildSuccessFeature(
                icon: Icons.person,
                title: 'Profile Setup Complete',
                description: 'Your personal metrics are configured',
              ),
              const SizedBox(height: 24),
              _buildSuccessFeature(
                icon: Icons.restaurant,
                title: 'Nutrition Goals Set',
                description: 'Meal plans tailored to your needs',
              ),
              const SizedBox(height: 24),
              _buildSuccessFeature(
                icon: Icons.bedtime,
                title: 'Sleep Schedule Optimized',
                description: 'Your ideal rest duration is configured',
              ),
              const SizedBox(height: 24),
              _buildSuccessFeature(
                icon: Icons.fitness_center,
                title: 'Fitness Plan Ready',
                description: 'Workouts that fit your lifestyle',
              ),
              
              const SizedBox(height: 60),
              
              // Continue to Dashboard Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    // Sync all data to Firestore after personalization
                    final appState = Provider.of<AppState>(context, listen: false);
                    try {
                      final syncService = SyncService();
                      if (syncService.isAuthenticated) {
                        await syncService.syncAllDataToFirestore(appState);
                      }
                    } catch (e) {
                      print('⚠️ Error syncing data: $e');
                      // Continue anyway
                    }
                    
                    Navigator.pushNamedAndRemoveUntil(
                      context, 
                      '/home', 
                      (route) => false,
                      arguments: const MainShellArguments(initialIndex: 0),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Continue to Dashboard',
                    style: GoogleFonts.poppins(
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

  Widget _buildSuccessFeature({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.grey[600],
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
