import 'package:flutter/material.dart';
import 'dart:math' as math;

class PageTransitions {
  // Slide Transition
  static Widget slideTransition({
    required Widget child,
    required Animation<double> animation,
    SlideDirection direction = SlideDirection.rightToLeft,
  }) {
    Offset begin;
    switch (direction) {
      case SlideDirection.rightToLeft:
        begin = const Offset(1.0, 0.0);
        break;
      case SlideDirection.leftToRight:
        begin = const Offset(-1.0, 0.0);
        break;
      case SlideDirection.topToBottom:
        begin = const Offset(0.0, -1.0);
        break;
      case SlideDirection.bottomToTop:
        begin = const Offset(0.0, 1.0);
        break;
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: begin,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      )),
      child: child,
    );
  }

  // Fade Transition
  static Widget fadeTransition({
    required Widget child,
    required Animation<double> animation,
  }) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }

  // Scale Transition
  static Widget scaleTransition({
    required Widget child,
    required Animation<double> animation,
    double beginScale = 0.8,
    double endScale = 1.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: beginScale,
        end: endScale,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      )),
      child: child,
    );
  }

  // Rotation Transition
  static Widget rotationTransition({
    required Widget child,
    required Animation<double> animation,
    double beginAngle = 0.0,
    double endAngle = 2 * math.pi,
  }) {
    return RotationTransition(
      turns: Tween<double>(
        begin: beginAngle,
        end: endAngle,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      )),
      child: child,
    );
  }

  // Combined Slide and Fade Transition
  static Widget slideFadeTransition({
    required Widget child,
    required Animation<double> animation,
    SlideDirection direction = SlideDirection.rightToLeft,
  }) {
    Offset begin;
    switch (direction) {
      case SlideDirection.rightToLeft:
        begin = const Offset(0.3, 0.0);
        break;
      case SlideDirection.leftToRight:
        begin = const Offset(-0.3, 0.0);
        break;
      case SlideDirection.topToBottom:
        begin = const Offset(0.0, -0.3);
        break;
      case SlideDirection.bottomToTop:
        begin = const Offset(0.0, 0.3);
        break;
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: begin,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      )),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  // Combined Scale and Fade Transition
  static Widget scaleFadeTransition({
    required Widget child,
    required Animation<double> animation,
    double beginScale = 0.9,
    double endScale = 1.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: beginScale,
        end: endScale,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      )),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  // Elastic Transition
  static Widget elasticTransition({
    required Widget child,
    required Animation<double> animation,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.elasticOut,
      )),
      child: child,
    );
  }

  // Bounce Transition
  static Widget bounceTransition({
    required Widget child,
    required Animation<double> animation,
  }) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.bounceOut,
      )),
      child: child,
    );
  }

  // Custom Curve Transition
  static Widget customCurveTransition({
    required Widget child,
    required Animation<double> animation,
    Curve curve = Curves.easeInOut,
    TransitionType type = TransitionType.scale,
  }) {
    switch (type) {
      case TransitionType.scale:
        return ScaleTransition(
          scale: Tween<double>(
            begin: 0.8,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: curve,
          )),
          child: child,
        );
      case TransitionType.fade:
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      case TransitionType.slide:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: curve,
          )),
          child: child,
        );
      case TransitionType.rotation:
        return RotationTransition(
          turns: Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: curve,
          )),
          child: child,
        );
    }
  }
}

enum SlideDirection {
  rightToLeft,
  leftToRight,
  topToBottom,
  bottomToTop,
}

enum TransitionType {
  scale,
  fade,
  slide,
  rotation,
}

// Custom Page Route with Animations
class CustomPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final SlideDirection direction;
  final Duration duration;
  final Curve curve;

  CustomPageRoute({
    required this.child,
    this.direction = SlideDirection.rightToLeft,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return PageTransitions.slideFadeTransition(
              child: child,
              animation: animation,
              direction: direction,
            );
          },
        );
}

// Scale Page Route
class ScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;
  final Curve curve;

  ScalePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return PageTransitions.scaleFadeTransition(
              child: child,
              animation: animation,
            );
          },
        );
}

// Fade Page Route
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  FadePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return PageTransitions.fadeTransition(
              child: child,
              animation: animation,
            );
          },
        );
}

// Elastic Page Route
class ElasticPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  ElasticPageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 600),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return PageTransitions.elasticTransition(
              child: child,
              animation: animation,
            );
          },
        );
}

// Bounce Page Route
class BouncePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  BouncePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 500),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return PageTransitions.bounceTransition(
              child: child,
              animation: animation,
            );
          },
        );
}

// Custom Page Route Builder
class AnimatedPageRouteBuilder<T> extends PageRouteBuilder<T> {
  final Widget child;
  final PageTransitionType transitionType;
  final Duration duration;
  final Curve curve;
  final SlideDirection slideDirection;

  AnimatedPageRouteBuilder({
    required this.child,
    this.transitionType = PageTransitionType.slideFade,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    this.slideDirection = SlideDirection.rightToLeft,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            switch (transitionType) {
              case PageTransitionType.slide:
                return PageTransitions.slideTransition(
                  child: child,
                  animation: animation,
                  direction: slideDirection,
                );
              case PageTransitionType.fade:
                return PageTransitions.fadeTransition(
                  child: child,
                  animation: animation,
                );
              case PageTransitionType.scale:
                return PageTransitions.scaleTransition(
                  child: child,
                  animation: animation,
                );
              case PageTransitionType.rotation:
                return PageTransitions.rotationTransition(
                  child: child,
                  animation: animation,
                );
              case PageTransitionType.slideFade:
                return PageTransitions.slideFadeTransition(
                  child: child,
                  animation: animation,
                  direction: slideDirection,
                );
              case PageTransitionType.scaleFade:
                return PageTransitions.scaleFadeTransition(
                  child: child,
                  animation: animation,
                );
              case PageTransitionType.elastic:
                return PageTransitions.elasticTransition(
                  child: child,
                  animation: animation,
                );
              case PageTransitionType.bounce:
                return PageTransitions.bounceTransition(
                  child: child,
                  animation: animation,
                );
            }
          },
        );
}

enum PageTransitionType {
  slide,
  fade,
  scale,
  rotation,
  slideFade,
  scaleFade,
  elastic,
  bounce,
}

// Navigation Helper
class NavigationHelper {
  // Push with Custom Animation
  static Future<T?> pushWithAnimation<T>(
    BuildContext context,
    Widget page, {
    PageTransitionType transitionType = PageTransitionType.slideFade,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
    SlideDirection slideDirection = SlideDirection.rightToLeft,
  }) {
    return Navigator.push<T>(
      context,
      AnimatedPageRouteBuilder<T>(
        child: page,
        transitionType: transitionType,
        duration: duration,
        curve: curve,
        slideDirection: slideDirection,
      ),
    );
  }

  // Push and Replace with Animation
  static Future<T?> pushReplacementWithAnimation<T>(
    BuildContext context,
    Widget page, {
    PageTransitionType transitionType = PageTransitionType.slideFade,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
    SlideDirection slideDirection = SlideDirection.rightToLeft,
  }) {
    return Navigator.pushReplacement<T, dynamic>(
      context,
      AnimatedPageRouteBuilder<T>(
        child: page,
        transitionType: transitionType,
        duration: duration,
        curve: curve,
        slideDirection: slideDirection,
      ),
    );
  }

  // Push and Remove Until with Animation
  static Future<T?> pushAndRemoveUntilWithAnimation<T>(
    BuildContext context,
    Widget page,
    RoutePredicate predicate, {
    PageTransitionType transitionType = PageTransitionType.slideFade,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
    SlideDirection slideDirection = SlideDirection.rightToLeft,
  }) {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      AnimatedPageRouteBuilder<T>(
        child: page,
        transitionType: transitionType,
        duration: duration,
        curve: curve,
        slideDirection: slideDirection,
      ),
      predicate,
    );
  }

  // Pop with Animation
  static void popWithAnimation<T>(
    BuildContext context, {
    T? result,
  }) {
    Navigator.pop<T>(context, result);
  }
}
