import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BiometricAuthWidget extends StatelessWidget {
  final VoidCallback? onBiometricPressed;
  final bool isEnabled;

  const BiometricAuthWidget({
    Key? key,
    this.onBiometricPressed,
    this.isEnabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 1,
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
          SizedBox(height: 2.h),
          Text(
            'Or continue with',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      isDark ? AppTheme.textMutedDark : AppTheme.textMutedLight,
                ),
          ),
          SizedBox(height: 2.h),
          GestureDetector(
            onTap: isEnabled ? onBiometricPressed : null,
            child: Container(
              width: 15.w,
              height: 15.w,
              decoration: BoxDecoration(
                color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? AppTheme.shadowDark : AppTheme.shadowLight,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: kIsWeb
                      ? 'security'
                      : (defaultTargetPlatform == TargetPlatform.iOS
                          ? 'face'
                          : 'fingerprint'),
                  color: isEnabled
                      ? (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                      : (isDark
                          ? AppTheme.textMutedDark
                          : AppTheme.textMutedLight),
                  size: 6.w,
                ),
              ),
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            kIsWeb
                ? 'Browser Security'
                : (defaultTargetPlatform == TargetPlatform.iOS
                    ? 'Face ID'
                    : 'Fingerprint'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isEnabled
                      ? (isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight)
                      : (isDark
                          ? AppTheme.textMutedDark
                          : AppTheme.textMutedLight),
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
