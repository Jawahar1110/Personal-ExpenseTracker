import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TransactionCardWidget extends StatelessWidget {
  final Map<String, dynamic> transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onDuplicate;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool isSelected;

  const TransactionCardWidget({
    Key? key,
    required this.transaction,
    this.onEdit,
    this.onDuplicate,
    this.onShare,
    this.onDelete,
    this.onTap,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final amount = (transaction['amount'] as num?)?.toDouble() ?? 0.0;
    final isExpense = (transaction['type'] as String?) == 'expense';
    final category = transaction['category'] as String? ?? 'Other';
    final description =
        transaction['description'] as String? ?? 'No description';
    final date = transaction['date'] as DateTime? ?? DateTime.now();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Slidable(
        key: ValueKey(transaction['id']),
        startActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onEdit?.call(),
              backgroundColor:
                  isDarkMode ? AppTheme.primaryDark : AppTheme.primaryLight,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Edit',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onDuplicate?.call(),
              backgroundColor:
                  isDarkMode ? AppTheme.accentDark : AppTheme.accentLight,
              foregroundColor: Colors.white,
              icon: Icons.copy,
              label: 'Duplicate',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onShare?.call(),
              backgroundColor:
                  isDarkMode ? AppTheme.secondaryDark : AppTheme.secondaryLight,
              foregroundColor: Colors.white,
              icon: Icons.share,
              label: 'Share',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onDelete?.call(),
              backgroundColor:
                  isDarkMode ? AppTheme.warningDark : AppTheme.warningLight,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDarkMode
                      ? AppTheme.primaryDark.withValues(alpha: 0.1)
                      : AppTheme.primaryLight.withValues(alpha: 0.1))
                  : (isDarkMode ? AppTheme.cardDark : AppTheme.cardLight),
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(
                      color: isDarkMode
                          ? AppTheme.primaryDark
                          : AppTheme.primaryLight,
                      width: 2,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color:
                      isDarkMode ? AppTheme.shadowDark : AppTheme.shadowLight,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                // Category Icon
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category, isDarkMode)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: _getCategoryIcon(category),
                      color: _getCategoryColor(category, isDarkMode),
                      size: 6.w,
                    ),
                  ),
                ),
                SizedBox(width: 3.w),

                // Transaction Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        description,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode
                                      ? AppTheme.textPrimaryDark
                                      : AppTheme.textPrimaryLight,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        category,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDarkMode
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        _formatDate(date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDarkMode
                                  ? AppTheme.textMutedDark
                                  : AppTheme.textMutedLight,
                            ),
                      ),
                    ],
                  ),
                ),

                // Amount
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isExpense ? '-' : '+'}\$${amount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isExpense
                                ? (isDarkMode
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight)
                                : (isDarkMode
                                    ? AppTheme.secondaryDark
                                    : AppTheme.secondaryLight),
                          ),
                    ),
                    if (isSelected) ...[
                      SizedBox(height: 1.h),
                      CustomIconWidget(
                        iconName: 'check_circle',
                        color: isDarkMode
                            ? AppTheme.primaryDark
                            : AppTheme.primaryLight,
                        size: 5.w,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return 'restaurant';
      case 'travel':
        return 'directions_car';
      case 'shopping':
        return 'shopping_bag';
      case 'bills':
        return 'receipt';
      case 'entertainment':
        return 'movie';
      case 'health':
        return 'local_hospital';
      case 'education':
        return 'school';
      case 'salary':
        return 'work';
      case 'freelance':
        return 'computer';
      case 'investment':
        return 'trending_up';
      default:
        return 'category';
    }
  }

  Color _getCategoryColor(String category, bool isDarkMode) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFFF6B6B);
      case 'travel':
        return const Color(0xFF4ECDC4);
      case 'shopping':
        return const Color(0xFFFFE66D);
      case 'bills':
        return const Color(0xFF95E1D3);
      case 'entertainment':
        return const Color(0xFFA8E6CF);
      case 'health':
        return const Color(0xFFFFB3BA);
      case 'education':
        return const Color(0xFFBAE1FF);
      case 'salary':
        return isDarkMode ? AppTheme.secondaryDark : AppTheme.secondaryLight;
      case 'freelance':
        return isDarkMode ? AppTheme.accentDark : AppTheme.accentLight;
      case 'investment':
        return const Color(0xFF88D8B0);
      default:
        return isDarkMode
            ? AppTheme.textSecondaryDark
            : AppTheme.textSecondaryLight;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
