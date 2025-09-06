import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SecurityIndicatorWidget extends StatelessWidget {
  const SecurityIndicatorWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: (isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight)
              .withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'security',
            color: isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight,
            size: 4.w,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              'Your data is protected with SSL encryption',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppTheme.secondaryDark
                        : AppTheme.secondaryLight,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          CustomIconWidget(
            iconName: 'verified',
            color: isDark ? AppTheme.secondaryDark : AppTheme.secondaryLight,
            size: 4.w,
          ),
        ],
      ),
    );
  }
}
