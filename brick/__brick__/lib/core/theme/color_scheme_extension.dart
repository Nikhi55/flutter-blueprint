import 'package:flutter/material.dart';
import 'package:{{project_name.snakeCase()}}/core/theme/app_colors.dart';

class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.success,
    required this.warning,
    required this.info,
    required this.onSuccess,
    required this.onWarning,
    required this.onInfo,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color onSuccess;
  final Color onWarning;
  final Color onInfo;

  static const light = AppColorScheme(
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    onSuccess: Colors.white,
    onWarning: Colors.white,
    onInfo: Colors.white,
  );

  static const dark = AppColorScheme(
    success: AppColors.success,
    warning: AppColors.warning,
    info: AppColors.info,
    onSuccess: Colors.black,
    onWarning: Colors.black,
    onInfo: Colors.black,
  );

  @override
  AppColorScheme copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? onSuccess,
    Color? onWarning,
    Color? onInfo,
  }) {
    return AppColorScheme(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      onSuccess: onSuccess ?? this.onSuccess,
      onWarning: onWarning ?? this.onWarning,
      onInfo: onInfo ?? this.onInfo,
    );
  }

  @override
  AppColorScheme lerp(covariant AppColorScheme? other, double t) {
    if (other == null) return this;
    return AppColorScheme(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
    );
  }
}
