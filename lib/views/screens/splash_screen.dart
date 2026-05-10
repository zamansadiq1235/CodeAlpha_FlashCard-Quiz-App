import 'package:flashcard_quiz_app/viewmodels/splash_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'study_screen.dart';
import '../widgets/splashWidgets/ambient_background_icons.dart';
import '../widgets/splashWidgets/custom-paint.dart';
import '../widgets/splashWidgets/flashcard_icon.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late final AnimationController _logoCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _waveCtrl;
  late final AnimationController _iconsCtrl;

  // Logo animations
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;

  // Text animations
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  // Ambient icon animations
  late final Animation<double> _iconsOpacity;

  @override
  void initState() {
    super.initState();

    // ── Logo ──
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = CurvedAnimation(
      parent: _logoCtrl,
      curve: Curves.elasticOut,
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // ── Text ──
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));

    // ── Waves (continuous) ──
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // ── Ambient icons ──
    _iconsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _iconsOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _iconsCtrl, curve: Curves.easeIn),
    );

    // ── Sequence ──
    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _iconsCtrl.forward();
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _textCtrl.forward();

    // Kick off the provider's async work
    if (mounted) {
      await context.read<SplashViewModel>().initialize();
      if (mounted) {
        _navigateToHome();
      }
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => StudyScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _waveCtrl.dispose();
    _iconsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6E8),
      body: Stack(
        children: [
          // ── Ambient decorative icons ──
          FadeTransition(
            opacity: _iconsOpacity,
            child: const AmbientIcons(),
          ),

          // ── Bottom wave landscape ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) => WavePainter(progress: _waveCtrl.value),
            ),
          ),

          // ── Center content ──
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo
                FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: const FlashCardIcon(),
                  ),
                ),

                const SizedBox(height: 28),

                // Title + tagline
                FadeTransition(
                  opacity: _textOpacity,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'FlashCards',
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A3D1A),
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                ),
                              ),
                              TextSpan(
                                text: '\nQuiz',
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF3A8C3A),
                                  letterSpacing: -0.5,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Learn. Practice. Remember.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF4A6B4A),
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
