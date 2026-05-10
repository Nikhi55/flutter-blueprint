import 'package:flutter/material.dart';
{{#include_responsive}}
import 'package:{{project_name.snakeCase()}}/core/responsive/responsive_breakpoints.dart';
import 'package:{{project_name.snakeCase()}}/core/responsive/responsive_value.dart';
{{/include_responsive}}

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  EdgeInsets get viewPadding => mediaQuery.viewPadding;
  EdgeInsets get viewInsets => mediaQuery.viewInsets;

  bool get isDarkMode => theme.brightness == Brightness.dark;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

{{#include_responsive}}
  bool get isMobile => ResponsiveBreakpoints.isMobile(screenWidth);
  bool get isTablet => ResponsiveBreakpoints.isTablet(screenWidth);
  bool get isDesktop => ResponsiveBreakpoints.isDesktop(screenWidth);
  DeviceType get deviceType => ResponsiveBreakpoints.deviceType(screenWidth);

  T responsiveValue<T>({required T mobile, T? tablet, T? desktop}) {
    return ResponsiveValue<T>(mobile: mobile, tablet: tablet, desktop: desktop)
        .resolve(screenWidth);
  }
{{/include_responsive}}
}
