// RESPONSIVE_FILE
enum DeviceType { mobile, tablet, desktop }

class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  /// Width below which device is considered [DeviceType.mobile].
  static double mobile = 600;

  /// Width below which device is considered [DeviceType.tablet].
  /// Anything >= this is [DeviceType.desktop].
  static double tablet = 1200;

  /// Override the default breakpoints.
  /// Call once in main.dart before runApp if needed.
  static void configure({double? mobile, double? tablet}) {
    if (mobile != null) ResponsiveBreakpoints.mobile = mobile;
    if (tablet != null) ResponsiveBreakpoints.tablet = tablet;
  }

  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < tablet;
  static bool isDesktop(double width) => width >= tablet;

  static DeviceType deviceType(double width) {
    if (isMobile(width)) return DeviceType.mobile;
    if (isTablet(width)) return DeviceType.tablet;
    return DeviceType.desktop;
  }
}
