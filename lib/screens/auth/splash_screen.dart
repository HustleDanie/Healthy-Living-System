import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Preload onboarding images immediately
    _preloadOnboardingImages();
    
    // Navigate to onboarding after 2 seconds (gives time for images to preload)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/onboarding');
      }
    });
  }

  Future<void> _preloadOnboardingImages() async {
    final imagePaths = [
      'assets/images/pic5.jpg',
      'assets/images/pic1.jpg',
      'assets/images/pic2.jpg',
      'assets/images/pic3.jpg',
      'assets/images/pic6.jpg',
    ];
    
    // Preload all images in parallel
    final futures = imagePaths.map((path) => 
      precacheImage(AssetImage(path), context)
    );
    
    // Wait for all images to be cached
    await Future.wait(futures);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}