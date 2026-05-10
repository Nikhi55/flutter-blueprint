// RESPONSIVE_FILE
import 'package:flutter/widgets.dart';
import 'package:{{project_name.snakeCase()}}/core/responsive/responsive_breakpoints.dart';

class ResponsiveValue<T> {
  const ResponsiveValue({
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  const ResponsiveValue.all(T value)
      : mobile = value,
        tablet = value,
        desktop = value;

  final T mobile;
  final T? tablet;
  final T? desktop;

  T resolve(double width) {
    if (ResponsiveBreakpoints.isDesktop(width)) {
      return desktop ?? tablet ?? mobile;
    }
    if (ResponsiveBreakpoints.isTablet(width)) {
      return tablet ?? mobile;
    }
    return mobile;
  }

  static T of<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    return ResponsiveValue<T>(mobile: mobile, tablet: tablet, desktop: desktop)
        .resolve(width);
  }
}
