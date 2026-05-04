import 'package:curopilot_healthcare/Controller/splash_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    Get.put(SplashController());

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_fadeController);

    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.05,
    ).animate(_pulseController);

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final width = size.width;
    final height = size.height;

    final isTablet = width >= 600;

    return Scaffold(
      /// ✅ NO DEFAULT BACKGROUND - Prevent white flash
      backgroundColor: const Color(0xFF0F2A5F),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2A5F), Color(0xFF1E4FBF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * (isTablet ? 0.12 : 0.06),
              ),
              child: Column(
                children: [
                  const Spacer(),

                  /// LOGO
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      padding: EdgeInsets.all(width * 0.05),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/images/curopilot_logo.jpg",
                          width: width * (isTablet ? 0.15 : 0.22),
                          height: width * (isTablet ? 0.15 : 0.22),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  /// TITLE
                  Text(
                    'app_name'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: width * (isTablet ? 0.045 : 0.07),
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),

                  SizedBox(height: height * 0.01),

                  /// SUBTITLE
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.1),
                    child: Text(
                      'real_time_emergency_coordination'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.035,
                        color: Colors.white70,
                        height: 1.4,
                      ),
                    ),
                  ),

                  const Spacer(),

                  /// LOADER
                  ClipRRect(
                    borderRadius: BorderRadius.circular(width * 0.08),
                    child: LinearProgressIndicator(
                      minHeight: height * 0.008,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.02),

                  /// LOADING TEXT
                  _LoadingText(width: width),

                  const Spacer(),

                  /// VERSION
                  Padding(
                    padding: EdgeInsets.only(bottom: height * 0.02),
                    child: Text(
                      'version_value'.trParams({'version': '1.0.0'}),
                      style: TextStyle(
                        fontSize: width * 0.03,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// LOADING TEXT
class _LoadingText extends StatefulWidget {
  final double width;

  const _LoadingText({required this.width});

  @override
  State<_LoadingText> createState() => _LoadingTextState();
}

class _LoadingTextState extends State<_LoadingText> {
  int dots = 0;

  @override
  void initState() {
    super.initState();

    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return false;

      setState(() {
        dots = (dots + 1) % 4;
      });
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      'initializing'.trParams({'dots': "." * dots}),
      style: TextStyle(
        fontSize: widget.width * 0.035,
        color: Colors.white.withOpacity(0.75),
      ),
    );
  }
}
