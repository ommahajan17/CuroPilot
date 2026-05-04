import 'package:flutter/material.dart';

/// 🎬 PRODUCTION-READY ANIMATIONS & TRANSITIONS
/// Optimized for smooth, professional healthcare UI
class AppAnimations {
  // ⏱️ STANDARD DURATIONS
  static const Duration fastTransition = Duration(milliseconds: 200);
  static const Duration mediumTransition = Duration(milliseconds: 400);
  static const Duration slowTransition = Duration(milliseconds: 600);
  static const Duration extraSlowTransition = Duration(milliseconds: 800);

  // 🎯 PAGE TRANSITIONS
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve enterCurve = Curves.easeOut;
  static const Curve exitCurve = Curves.easeIn;

  /// 🔄 FADE-IN ANIMATION
  static Widget fadeIn({
    required Widget child,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeOut,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: curve,
      builder:
          (context, value, childWidget) =>
              Opacity(opacity: value, child: childWidget),
      child: child,
    );
  }

  /// ↗️ SLIDE & FADE ANIMATION
  static Widget slideInFromBottom({
    required Widget child,
    Duration duration = const Duration(milliseconds: 400),
    Offset beginOffset = const Offset(0, 30),
  }) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween(begin: beginOffset, end: Offset.zero),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder:
          (context, offset, childWidget) => Opacity(
            opacity: 1.0 - (offset.dy.abs() / beginOffset.dy).clamp(0.0, 0.5),
            child: Transform.translate(offset: offset, child: childWidget),
          ),
      child: child,
    );
  }

  /// 📈 SCALE & FADE ANIMATION (for buttons)
  static Widget scaleIn({
    required Widget child,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1.0),
      duration: duration,
      curve: Curves.elasticOut,
      builder:
          (context, value, childWidget) => Opacity(
            opacity: value.clamp(0.7, 1.0),
            child: Transform.scale(scale: value, child: childWidget),
          ),
      child: child,
    );
  }

  /// 🎨 COLOR TRANSITION ANIMATION
  static Widget colorTransition({
    required Widget child,
    required Color fromColor,
    required Color toColor,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(begin: fromColor, end: toColor),
      duration: duration,
      builder:
          (context, color, childWidget) => ColorFiltered(
            colorFilter: ColorFilter.mode(color ?? toColor, BlendMode.multiply),
            child: childWidget,
          ),
      child: child,
    );
  }

  /// 🌊 STAGGERED LIST ANIMATION
  static List<Widget> staggeredList({
    required List<Widget> items,
    Duration itemDelay = const Duration(milliseconds: 80),
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return List<Widget>.generate(
      items.length,
      (index) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: duration,
        curve: Curves.easeOut,
        builder:
            (context, value, childWidget) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: childWidget,
              ),
            ),
        child: items[index],
      ),
    );
  }

  /// 🔘 BUTTON PRESS ANIMATION
  static Widget buttonPressEffect({
    required Widget child,
    required VoidCallback onPressed,
    Color? rippleColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        splashColor:
            rippleColor?.withOpacity(0.5) ?? Colors.blue.withOpacity(0.3),
        highlightColor:
            rippleColor?.withOpacity(0.3) ?? Colors.blue.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }

  /// 💫 PULSE ANIMATION (for attention)
  static Widget pulse({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1500),
    double minOpacity = 0.6,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: minOpacity, end: 1.0),
      duration: duration,
      curve: Curves.easeInOut,
      builder:
          (context, value, childWidget) =>
              Opacity(opacity: value, child: childWidget),
      child: child,
    );
  }

  /// 📊 LOADING SKELETON ANIMATION
  static Widget shimmer({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1500),
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.linear,
      builder: (context, value, childWidget) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 - value * 2, 0.0),
              end: Alignment(1.0 - value * 2, 0.0),
              colors: const [
                Colors.transparent,
                Colors.white30,
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: childWidget,
        );
      },
      child: child,
    );
  }
}

/// 🎬 PAGE ROUTE TRANSITIONS
class CustomPageTransition<T> extends PageRoute<T> {
  final Widget Function(
    BuildContext,
    Animation<double>,
    Animation<double>,
    Widget,
  )
  transitionsBuilder;
  final Widget child;

  CustomPageTransition({required this.child, required this.transitionsBuilder});

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return child;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return transitionsBuilder(context, animation, secondaryAnimation, child);
  }

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);
}

/// 🚀 HEALTHCARE-OPTIMIZED PAGE TRANSITIONS
class HealthcarePageTransitions {
  /// SMOOTH SLIDE & FADE (recommended for navigation)
  static PageRoute<T> slideAndFade<T>({
    required Widget child,
    required BuildContext context,
  }) {
    return CustomPageTransition<T>(
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(0.0, 0.3),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        final offsetAnimation = animation.drive(tween);
        final fadeAnimation = animation.drive(
          Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeOut)),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(position: offsetAnimation, child: child),
        );
      },
    );
  }

  /// SCALE TRANSITION (recommended for dialogs)
  static PageRoute<T> scale<T>({
    required Widget child,
    required BuildContext context,
  }) {
    return CustomPageTransition<T>(
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final scaleTween = Tween(
          begin: 0.85,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut));
        final scaleAnimation = animation.drive(scaleTween);

        return ScaleTransition(scale: scaleAnimation, child: child);
      },
    );
  }

  /// ROTATE TRANSITION (attention-grabbing)
  static PageRoute<T> rotate<T>({
    required Widget child,
    required BuildContext context,
  }) {
    return CustomPageTransition<T>(
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final rotateTween = Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        final rotateAnimation = animation.drive(rotateTween);

        return RotationTransition(
          turns: rotateAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
      },
    );
  }
}
