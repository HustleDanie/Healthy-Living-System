import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../chat/ai_chat_screen.dart';

class DashboardOverviewScreen extends StatefulWidget {
  const DashboardOverviewScreen({super.key});

  @override
  State<DashboardOverviewScreen> createState() => _DashboardOverviewScreenState();
}

class _DashboardOverviewScreenState extends State<DashboardOverviewScreen> with TickerProviderStateMixin {
  AnimationController? _scoreAnimationController;
  AnimationController? _fadeAnimationController;
  AnimationController? _scaleAnimationController;
  Animation<double>? _scoreAnimation;
  Animation<double>? _fadeAnimation;
  Animation<double>? _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Score counter animation
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    // Fade in animation
    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Scale animation
    _scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController!,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeAnimationController!,
      curve: Curves.easeOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleAnimationController!,
      curve: Curves.elasticOut,
    ));
    
    // Start animations with a small delay to ensure proper initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fadeAnimationController?.forward();
      _scaleAnimationController?.forward();
      _scoreAnimationController?.forward();
    });
  }

  @override
  void dispose() {
    _scoreAnimationController?.dispose();
    _fadeAnimationController?.dispose();
    _scaleAnimationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_getGreeting()}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Consumer<AppState>(
                          builder: (context, appState, child) {
                            return Text(
                              'Welcome back, ${appState.userName}',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                                letterSpacing: -0.3,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                        child: const Icon(
                          Icons.person_outline,
                          color: Color(0xFF1565C0),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: Consumer<AppState>(
                builder: (context, appState, child) {
                  return Stack(
                    children: [
                      // Scrollable Health Score Content
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Center(
                          child: _buildHealthScore(appState),
                        ),
                      ),
                      
                      // Floating Chat Button
                      Positioned(
                        bottom: 24,
                        right: 24,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1565C0),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AiChatScreen(),
                                  ),
                                );
                              },
                              child: const Icon(
                                Icons.chat_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  // Helper function to get color based on health score (green at 100%, red at 0%)
  Color _getHealthScoreColor(double score) {
    // Clamp score between 0 and 100
    final clampedScore = score.clamp(0.0, 100.0);
    
    // Interpolate from red (0%) to normal green (100%)
    // Red: Color(0xFFE53935) or Colors.red[700]
    // Green: Color(0xFF4CAF50) or Colors.green (normal green)
    if (clampedScore >= 100) {
      return const Color(0xFF4CAF50); // Normal green
    } else if (clampedScore <= 0) {
      return const Color(0xFFE53935); // Dark red
    }
    
    // Linear interpolation - smooth transition from red to normal green
    final ratio = clampedScore / 100.0;
    final red = (0xE5 + (0x4C - 0xE5) * ratio).round().clamp(0, 255);
    final green = (0x39 + (0xAF - 0x39) * ratio).round().clamp(0, 255);
    final blue = (0x35 + (0x50 - 0x35) * ratio).round().clamp(0, 255);
    
    return Color.fromARGB(255, red, green, blue);
  }
  
  // Helper function to get icon based on health score (gradual transition)
  IconData _getHealthScoreIcon(double score) {
    if (score >= 90) {
      return Icons.check_circle; // Excellent
    } else if (score >= 80) {
      return Icons.check_circle_outline; // Great
    } else if (score >= 70) {
      return Icons.thumb_up_outlined; // Good
    } else if (score >= 60) {
      return Icons.info_outline; // Fair
    } else if (score >= 50) {
      return Icons.warning_amber_outlined; // Needs Improvement
    } else {
      return Icons.warning_rounded; // Poor
    }
  }

  Widget _buildHealthScore(AppState appState) {
    final healthScore = appState.calculateHealthScore();
    final status = appState.getHealthScoreStatus(healthScore);
    final sleepScore = appState.calculateSleepScore();
    final fitnessScore = appState.calculateFitnessScore();
    final nutritionScore = appState.calculateNutritionScore();
    final scoreColor = _getHealthScoreColor(healthScore);
    
    return AnimatedBuilder(
      animation: Listenable.merge([
        _fadeAnimation ?? const AlwaysStoppedAnimation(1.0),
        _scaleAnimation ?? const AlwaysStoppedAnimation(1.0),
        _scoreAnimation ?? const AlwaysStoppedAnimation(1.0),
      ]),
      builder: (context, child) {
        // Ensure all animation values are properly bounded
        final fadeValue = (_fadeAnimation?.value ?? 1.0).clamp(0.0, 1.0);
        final scaleValue = (_scaleAnimation?.value ?? 1.0).clamp(0.0, 1.0);
        
        return Transform.scale(
          scale: scaleValue.clamp(0.0, 2.0), // Scale can be > 1.0, but clamp to reasonable range
          child: Opacity(
            opacity: fadeValue.clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  FadeTransition(
                    opacity: AlwaysStoppedAnimation(fadeValue.clamp(0.0, 1.0)),
                    child: Text(
                      'Health Score',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Main Score Circle with animated counter
                  ScaleTransition(
                    scale: AlwaysStoppedAnimation(scaleValue),
                    child: SizedBox(
                      width: 180,
                      height: 180,
                      child: Stack(
                        children: [
                          // Background circle
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey[50],
                            ),
                          ),
                          // Progress circle with fill animation - use TweenAnimationBuilder to update when score changes
                          TweenAnimationBuilder<double>(
                            key: ValueKey('main_progress_$healthScore'),
                            duration: const Duration(milliseconds: 1500),
                            tween: Tween(begin: 0.0, end: healthScore),
                            curve: Curves.easeOutCubic,
                            builder: (context, animatedProgress, child) {
                              final animatedScoreColor = _getHealthScoreColor(animatedProgress);
                              return CustomPaint(
                                size: const Size(180, 180),
                                painter: CircularProgressPainter(
                                  progress: (animatedProgress / 100).clamp(0.0, 1.0),
                                  strokeWidth: 14,
                                  backgroundColor: Colors.grey[200]!,
                                  progressColor: animatedScoreColor,
                                ),
                              );
                            },
                          ),
                          // Center content with icon and percentage - use TweenAnimationBuilder to update when score changes
                          Center(
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('main_score_$healthScore'),
                              duration: const Duration(milliseconds: 1500),
                              tween: Tween(begin: 0.0, end: healthScore),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedScoreValue, child) {
                                final animatedScore = animatedScoreValue.round();
                                final animatedScoreDouble = animatedScore.toDouble();
                                final animatedScoreColor = _getHealthScoreColor(animatedScoreDouble);
                                final animatedIcon = _getHealthScoreIcon(animatedScoreDouble);
                                return FadeTransition(
                                  opacity: AlwaysStoppedAnimation(fadeValue.clamp(0.0, 1.0)),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Icon indicator with smooth transition
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 300),
                                        child: Icon(
                                          animatedIcon,
                                          key: ValueKey(animatedIcon),
                                          color: animatedScoreColor,
                                          size: 32,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      // Percentage with color transition
                                      Text(
                                        '$animatedScore%',
                                        style: TextStyle(
                                          fontSize: 48,
                                          fontWeight: FontWeight.w700,
                                          color: animatedScoreColor,
                                          height: 1.0,
                                          letterSpacing: -1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Status with dynamic color
                  FadeTransition(
                    opacity: AlwaysStoppedAnimation(fadeValue.clamp(0.0, 1.0)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: scoreColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: scoreColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: scoreColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Category Scores with staggered animation
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildAnimatedCategoryScore(
                        icon: Icons.bed,
                        score: sleepScore,
                        label: 'Sleep',
                        delay: 0,
                        progressColor: const Color(0xFF2196F3),
                        onTap: () => Navigator.pushNamed(context, '/tab_sleep'),
                      ),
                      _buildAnimatedCategoryScore(
                        icon: Icons.directions_run,
                        score: fitnessScore,
                        label: 'Fitness',
                        delay: 200,
                        progressColor: const Color(0xFFFF9800),
                        onTap: () => Navigator.pushNamed(context, '/tab_fitness'),
                      ),
                      _buildAnimatedCategoryScore(
                        icon: Icons.restaurant,
                        score: nutritionScore,
                        label: 'Nutrition',
                        delay: 400,
                        progressColor: const Color(0xFF4CAF50),
                        onTap: () => Navigator.pushNamed(context, '/tab_nutrition'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedCategoryScore({
    required IconData icon,
    required double score,
    required String label,
    required int delay,
    required Color progressColor,
    required VoidCallback onTap,
  }) {
    // Use score as key to force rebuild when score changes
    return TweenAnimationBuilder<double>(
      key: ValueKey('category_${label}_$score'),
      duration: Duration(milliseconds: 800 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                children: [
                  // Circular progress with icon and fill animation
                  TweenAnimationBuilder<double>(
                    key: ValueKey('progress_${label}_$score'),
                    duration: Duration(milliseconds: 1200 + delay),
                    tween: Tween(begin: 0.0, end: score),
                    curve: Curves.easeOutCubic,
                    builder: (context, scoreValue, child) {
                      return SizedBox(
                        width: 70,
                        height: 70,
                        child: Stack(
                          children: [
                            // Background circle
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.grey[50],
                              ),
                            ),
                            // Progress circle with fill animation
                            CustomPaint(
                              size: const Size(70, 70),
                              painter: CircularProgressPainter(
                                progress: (scoreValue / 100).clamp(0.0, 1.0),
                                strokeWidth: 5,
                                backgroundColor: Colors.grey[200]!,
                                progressColor: progressColor,
                              ),
                            ),
                            // Center icon
                            Center(
                              child: Icon(
                                icon,
                                color: const Color(0xFF1565C0),
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Score with counter animation
                  TweenAnimationBuilder<double>(
                    key: ValueKey('score_text_${label}_$score'),
                    duration: Duration(milliseconds: 1200 + delay),
                    tween: Tween(begin: 0.0, end: score),
                    curve: Curves.easeOutCubic,
                    builder: (context, scoreValue, child) {
                      return Text(
                        '${scoreValue.round()}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                          letterSpacing: -0.2,
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 6),
                  
                  // Label with fade animation
                  TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 500 + delay),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOut,
                    builder: (context, labelValue, child) {
                      return Opacity(
                        opacity: labelValue.clamp(0.0, 1.0),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                            letterSpacing: 0.3,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color backgroundColor;
  final Color progressColor;

  CircularProgressPainter({
    required this.progress,
    required this.strokeWidth,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc - ensure progress is within valid range
    final clampedProgress = progress.clamp(0.0, 1.0);
    if (clampedProgress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final startAngle = -90 * (3.14159 / 180); // Start from top
      final sweepAngle = 2 * 3.14159 * clampedProgress; // Progress in radians

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return oldDelegate is CircularProgressPainter &&
        (oldDelegate.progress != progress ||
            oldDelegate.strokeWidth != strokeWidth ||
            oldDelegate.backgroundColor != backgroundColor ||
            oldDelegate.progressColor != progressColor);
  }
}