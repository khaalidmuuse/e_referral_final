import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Responsive {
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  static const double largeDesktopBreakpoint = 1600;

  // Screen Size Detection
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  static bool isLargeDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  // Responsive Width
  static double getResponsiveWidth(BuildContext context, {
    double mobile = 1.0,
    double tablet = 0.8,
    double desktop = 0.6,
    double largeDesktop = 0.5,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < mobileBreakpoint) {
      return screenWidth * mobile;
    } else if (screenWidth < tabletBreakpoint) {
      return screenWidth * tablet;
    } else if (screenWidth < desktopBreakpoint) {
      return screenWidth * desktop;
    } else {
      return screenWidth * largeDesktop;
    }
  }

  // Responsive Padding
  static EdgeInsets getResponsivePadding(BuildContext context, {
    double mobile = 16.0,
    double tablet = 24.0,
    double desktop = 32.0,
    double largeDesktop = 48.0,
  }) {
    if (isMobile(context)) {
      return EdgeInsets.all(mobile);
    } else if (isTablet(context)) {
      return EdgeInsets.all(tablet);
    } else if (isDesktop(context)) {
      return EdgeInsets.all(desktop);
    } else {
      return EdgeInsets.all(largeDesktop);
    }
  }

  // Responsive Font Size
  static double getResponsiveFontSize(BuildContext context, {
    double mobile = 14.0,
    double tablet = 16.0,
    double desktop = 18.0,
    double largeDesktop = 20.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else if (isDesktop(context)) {
      return desktop;
    } else {
      return largeDesktop;
    }
  }

  // Responsive Spacing
  static double getResponsiveSpacing(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
    double largeDesktop = 20.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else if (isDesktop(context)) {
      return desktop;
    } else {
      return largeDesktop;
    }
  }

  // Responsive Border Radius
  static double getResponsiveBorderRadius(BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
    double largeDesktop = 20.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else if (isDesktop(context)) {
      return desktop;
    } else {
      return largeDesktop;
    }
  }

  // Responsive Grid Columns
  static int getResponsiveGridColumns(BuildContext context) {
    if (isMobile(context)) {
      return 1;
    } else if (isTablet(context)) {
      return 2;
    } else if (isDesktop(context)) {
      return 3;
    } else {
      return 4;
    }
  }

  // Responsive Card Width
  static double getResponsiveCardWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isMobile(context)) {
      return screenWidth - 32; // Full width minus padding
    } else if (isTablet(context)) {
      return (screenWidth - 48) / 2; // Two columns
    } else if (isDesktop(context)) {
      return (screenWidth - 64) / 3; // Three columns
    } else {
      return (screenWidth - 80) / 4; // Four columns
    }
  }

  // Responsive List Item Height
  static double getResponsiveListItemHeight(BuildContext context) {
    if (isMobile(context)) {
      return 80.0;
    } else if (isTablet(context)) {
      return 100.0;
    } else if (isDesktop(context)) {
      return 120.0;
    } else {
      return 140.0;
    }
  }

  // Responsive Icon Size
  static double getResponsiveIconSize(BuildContext context, {
    double mobile = 20.0,
    double tablet = 24.0,
    double desktop = 28.0,
    double largeDesktop = 32.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else if (isDesktop(context)) {
      return desktop;
    } else {
      return largeDesktop;
    }
  }

  // Responsive Button Height
  static double getResponsiveButtonHeight(BuildContext context) {
    if (isMobile(context)) {
      return 48.0;
    } else if (isTablet(context)) {
      return 52.0;
    } else if (isDesktop(context)) {
      return 56.0;
    } else {
      return 60.0;
    }
  }

  // Responsive App Bar Height
  static double getResponsiveAppBarHeight(BuildContext context) {
    if (isMobile(context)) {
      return 56.0;
    } else if (isTablet(context)) {
      return 64.0;
    } else if (isDesktop(context)) {
      return 72.0;
    } else {
      return 80.0;
    }
  }

  // Responsive Bottom Navigation Height
  static double getResponsiveBottomNavHeight(BuildContext context) {
    if (isMobile(context)) {
      return 60.0;
    } else if (isTablet(context)) {
      return 70.0;
    } else if (isDesktop(context)) {
      return 80.0;
    } else {
      return 90.0;
    }
  }

  // Responsive FAB Size
  static double getResponsiveFABSize(BuildContext context) {
    if (isMobile(context)) {
      return 56.0;
    } else if (isTablet(context)) {
      return 64.0;
    } else if (isDesktop(context)) {
      return 72.0;
    } else {
      return 80.0;
    }
  }

  // Responsive Sidebar Width
  static double getResponsiveSidebarWidth(BuildContext context) {
    if (isMobile(context)) {
      return MediaQuery.of(context).size.width * 0.8;
    } else if (isTablet(context)) {
      return 280.0;
    } else if (isDesktop(context)) {
      return 320.0;
    } else {
      return 360.0;
    }
  }

  // Responsive Dialog Width
  static double getResponsiveDialogWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isMobile(context)) {
      return screenWidth - 32; // Full width minus padding
    } else if (isTablet(context)) {
      return screenWidth * 0.6; // 60% of screen width
    } else if (isDesktop(context)) {
      return screenWidth * 0.4; // 40% of screen width
    } else {
      return screenWidth * 0.3; // 30% of screen width
    }
  }

  // Responsive Text Scale Factor
  static double getResponsiveTextScaleFactor(BuildContext context) {
    if (isMobile(context)) {
      return 1.0;
    } else if (isTablet(context)) {
      return 1.1;
    } else if (isDesktop(context)) {
      return 1.2;
    } else {
      return 1.3;
    }
  }

  // Responsive Layout Builder
  static Widget responsiveLayout({
    required Widget mobile,
    Widget? tablet,
    Widget? desktop,
    Widget? largeDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < mobileBreakpoint) {
          return mobile;
        } else if (constraints.maxWidth < tabletBreakpoint) {
          return tablet ?? mobile;
        } else if (constraints.maxWidth < desktopBreakpoint) {
          return desktop ?? tablet ?? mobile;
        } else {
          return largeDesktop ?? desktop ?? tablet ?? mobile;
        }
      },
    );
  }

  // Responsive Value
  static T responsiveValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
    T? largeDesktop,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet ?? mobile;
    } else if (isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    } else {
      return largeDesktop ?? desktop ?? tablet ?? mobile;
    }
  }

  // Responsive Orientation
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  // Responsive Safe Area
  static EdgeInsets getResponsiveSafeArea(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  // Responsive Viewport
  static Size getResponsiveViewport(BuildContext context) {
    return MediaQuery.of(context).size;
  }

  // Responsive Device Pixel Ratio
  static double getResponsiveDevicePixelRatio(BuildContext context) {
    return MediaQuery.of(context).devicePixelRatio;
  }

  // Responsive Platform
  static bool isAndroid(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.android;
  }

  static bool isIOS(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.iOS;
  }

  // Responsive Accessibility
  static bool isAccessibilityEnabled(BuildContext context) {
    return MediaQuery.of(context).accessibleNavigation;
  }

  // Responsive Animation Duration
  static Duration getResponsiveAnimationDuration(BuildContext context) {
    if (isMobile(context)) {
      return const Duration(milliseconds: 200);
    } else if (isTablet(context)) {
      return const Duration(milliseconds: 250);
    } else if (isDesktop(context)) {
      return const Duration(milliseconds: 300);
    } else {
      return const Duration(milliseconds: 350);
    }
  }

  // Responsive Haptic Feedback
  static void responsiveHapticFeedback(BuildContext context) {
    if (isMobile(context)) {
      // Light haptic feedback for mobile
      HapticFeedback.lightImpact();
    } else {
      // Medium haptic feedback for larger screens
      HapticFeedback.mediumImpact();
    }
  }
}

// Responsive Widget
class ResponsiveWidget extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? largeDesktop;

  const ResponsiveWidget({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.largeDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Responsive.responsiveLayout(
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
      largeDesktop: largeDesktop,
    );
  }
}

// Responsive Container
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? mobileWidth;
  final double? tabletWidth;
  final double? desktopWidth;
  final double? largeDesktopWidth;
  final EdgeInsets? mobilePadding;
  final EdgeInsets? tabletPadding;
  final EdgeInsets? desktopPadding;
  final EdgeInsets? largeDesktopPadding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.mobileWidth,
    this.tabletWidth,
    this.desktopWidth,
    this.largeDesktopWidth,
    this.mobilePadding,
    this.tabletPadding,
    this.desktopPadding,
    this.largeDesktopPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Responsive.getResponsiveWidth(
        context,
        mobile: mobileWidth ?? 1.0,
        tablet: tabletWidth ?? 0.8,
        desktop: desktopWidth ?? 0.6,
        largeDesktop: largeDesktopWidth ?? 0.5,
      ),
      padding: Responsive.getResponsivePadding(
        context,
        mobile: mobilePadding?.left ?? 16.0,
        tablet: tabletPadding?.left ?? 24.0,
        desktop: desktopPadding?.left ?? 32.0,
        largeDesktop: largeDesktopPadding?.left ?? 48.0,
      ),
      child: child,
    );
  }
}

// Responsive Grid
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.getResponsiveGridColumns(context);
        final itemWidth = (constraints.maxWidth - (spacing * (columns - 1))) / columns;
        
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: children.map((child) {
            return SizedBox(
              width: itemWidth,
              child: child,
            );
          }).toList(),
        );
      },
    );
  }
}
