import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: "Welcome to Healthy Living",
      subtitle: "Your journey to better health starts here.",
      theme: "main",
    ),
    OnboardingPage(
      title: "Fuel Your Body Right",
      subtitle: "Smart tracking for meals & hydration.",
      theme: "nutrition",
    ),
    OnboardingPage(
      title: "Move Stronger, Live Longer",
      subtitle: "Personalized workouts built for you.",
      theme: "fitness",
    ),
    OnboardingPage(
      title: "Recharge with Better Rest",
      subtitle: "Track and optimize your nightly sleep.",
      theme: "sleep",
    ),
    OnboardingPage(
      title: "Find Your Calm",
      subtitle: "Mindfulness and exercises for balance.",
      theme: "wellness",
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Preload all images immediately when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preloadImages();
    });
  }

  Future<void> _preloadImages() async {
    final imagePaths = [
      'assets/images/pic5.jpg',
      'assets/images/pic1.jpg',
      'assets/images/pic2.jpg',
      'assets/images/pic3.jpg',
      'assets/images/pic6.jpg',
    ];
    
    // Preload all images and wait for them to complete
    // This ensures images are fully loaded into Flutter's image cache
    final futures = imagePaths.map((path) => 
      precacheImage(AssetImage(path), context)
    );
    
    // Wait for all images to be fully cached
    await Future.wait(futures);
    
    // Force a small delay to ensure cache is stable
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Get the page index from route arguments if available
    final pageIndex = ModalRoute.of(context)?.settings.arguments as int?;
    if (pageIndex != null && pageIndex >= 0 && pageIndex < _pages.length && pageIndex != _currentPage) {
      setState(() {
        _currentPage = pageIndex;
      });
      // Use WidgetsBinding to ensure the PageView is built before animating
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            pageIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void _joinUs() {
    Navigator.pushNamed(context, '/signup', arguments: _currentPage);
  }

  void _signIn() {
    Navigator.pushNamed(context, '/login', arguments: _currentPage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // PageView with background images
          // Use PageView (not builder) to keep all pages in memory for instant transitions
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            physics: const BouncingScrollPhysics(),
            children: _pages.map((page) => _buildPage(page)).toList(),
          ),
          
          // Foreground content overlay
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Text content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Title
                        Text(
                          _pages[_currentPage].title,
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Subtitle
                        Text(
                          _pages[_currentPage].subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  
                  const Spacer(flex: 1),
                  
                  // Action buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: [
                        // Primary button - Join Us
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _joinUs,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              'Join Us',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Secondary button - Sign In
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: _signIn,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(
                                color: Colors.white,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              'Sign In',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Page indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 12 : 8,
                        height: _currentPage == index ? 12 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index 
                              ? Colors.white 
                              : Colors.white54,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        
        // Get the image path for this page
        String? imagePath;
        if (page.theme == 'main') {
          imagePath = 'assets/images/pic5.jpg';
        } else if (page.theme == 'nutrition') {
          imagePath = 'assets/images/pic1.jpg';
        } else if (page.theme == 'sleep') {
          imagePath = 'assets/images/pic2.jpg';
        } else if (page.theme == 'fitness') {
          imagePath = 'assets/images/pic3.jpg';
        } else if (page.theme == 'wellness') {
          imagePath = 'assets/images/pic6.jpg';
        }
        
        return RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background - use cached images
              if (imagePath != null)
                SizedBox(
                  width: screenWidth,
                  height: screenHeight,
                  child: Image(
                    image: AssetImage(imagePath),
                    fit: BoxFit.cover,
                    width: screenWidth,
                    height: screenHeight,
                    // Use frameBuilder to ensure smooth display
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded) {
                        return child;
                      }
                      return AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: child,
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: Colors.white);
                    },
                  ),
                )
              else
                Container(
                  width: screenWidth,
                  height: screenHeight,
                  color: Colors.white,
                ),
              
              // Light overlay for better text readability on images
              if (imagePath != null)
                Container(
                  width: screenWidth,
                  height: screenHeight,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

}

class OnboardingPage {
  final String title;
  final String subtitle;
  final String theme;

  OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.theme,
  });
}