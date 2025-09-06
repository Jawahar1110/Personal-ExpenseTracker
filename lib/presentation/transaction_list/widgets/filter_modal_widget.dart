import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterModalWidget extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final Function(Map<String, dynamic>) onFiltersApplied;

  const FilterModalWidget({
    Key? key,
    required this.currentFilters,
    required this.onFiltersApplied,
  }) : super(key: key);

  @override
  State<FilterModalWidget> createState() => _FilterModalWidgetState();
}

class _FilterModalWidgetState extends State<FilterModalWidget> {
  late Map<String, dynamic> _filters;
  DateTimeRange? _dateRange;
  RangeValues _amountRange = const RangeValues(0, 10000);
  List<String> _selectedCategories = [];
  String _transactionType = 'all'; // all, income, expense

  final List<String> _categories = [
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Salary',
    'Freelance',
    'Investment',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _filters = Map<String, dynamic>.from(widget.currentFilters);
    _initializeFilters();
  }

  void _initializeFilters() {
    _dateRange = _filters['dateRange'] as DateTimeRange?;
    _amountRange =
        _filters['amountRange'] as RangeValues? ?? const RangeValues(0, 10000);
    _selectedCategories = List<String>.from(_filters['categories'] ?? []);
    _transactionType = _filters['type'] as String? ?? 'all';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: isDarkMode ? AppTheme.borderDark : AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transactions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: isDarkMode
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                    size: 6.w,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Range Section
                  _buildSectionTitle('Date Range'),
                  SizedBox(height: 2.h),
                  _buildDateRangeSelector(isDarkMode),
                  SizedBox(height: 3.h),

                  // Transaction Type Section
                  _buildSectionTitle('Transaction Type'),
                  SizedBox(height: 2.h),
                  _buildTransactionTypeSelector(isDarkMode),
                  SizedBox(height: 3.h),

                  // Amount Range Section
                  _buildSectionTitle('Amount Range'),
                  SizedBox(height: 2.h),
                  _buildAmountRangeSlider(isDarkMode),
                  SizedBox(height: 3.h),

                  // Categories Section
                  _buildSectionTitle('Categories'),
                  SizedBox(height: 2.h),
                  _buildCategorySelector(isDarkMode),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Action Buttons
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
              border: Border(
                top: BorderSide(
                  color:
                      isDarkMode ? AppTheme.borderDark : AppTheme.borderLight,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearFilters,
                    child: Text('Clear All'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDarkMode
                ? AppTheme.textPrimaryDark
                : AppTheme.textPrimaryLight,
          ),
    );
  }

  Widget _buildDateRangeSelector(bool isDarkMode) {
    return GestureDetector(
      onTap: _selectDateRange,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkMode ? AppTheme.borderDark : AppTheme.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _dateRange != null
                  ? '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}'
                  : 'Select date range',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _dateRange != null
                        ? (isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight)
                        : (isDarkMode
                            ? AppTheme.textMutedDark
                            : AppTheme.textMutedLight),
                  ),
            ),
            CustomIconWidget(
              iconName: 'calendar_today',
              color: isDarkMode
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              size: 5.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTypeSelector(bool isDarkMode) {
    return Row(
      children: [
        _buildTypeChip('All', 'all', isDarkMode),
        SizedBox(width: 2.w),
        _buildTypeChip('Income', 'income', isDarkMode),
        SizedBox(width: 2.w),
        _buildTypeChip('Expense', 'expense', isDarkMode),
      ],
    );
  }

  Widget _buildTypeChip(String label, String value, bool isDarkMode) {
    final isSelected = _transactionType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _transactionType = value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDarkMode ? AppTheme.primaryDark : AppTheme.primaryLight)
                : (isDarkMode ? AppTheme.cardDark : AppTheme.cardLight),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? (isDarkMode ? AppTheme.primaryDark : AppTheme.primaryLight)
                  : (isDarkMode ? AppTheme.borderDark : AppTheme.borderLight),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? Colors.white
                        : (isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountRangeSlider(bool isDarkMode) {
    return Column(
      children: [
        RangeSlider(
          values: _amountRange,
          min: 0,
          max: 10000,
          divisions: 100,
          labels: RangeLabels(
            '\$${_amountRange.start.round()}',
            '\$${_amountRange.end.round()}',
          ),
          onChanged: (values) => setState(() => _amountRange = values),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '\$${_amountRange.start.round()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDarkMode
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                  ),
            ),
            Text(
              '\$${_amountRange.end.round()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDarkMode
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategorySelector(bool isDarkMode) {
    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: _categories.map((category) {
        final isSelected = _selectedCategories.contains(category);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedCategories.remove(category);
              } else {
                _selectedCategories.add(category);
              }
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDarkMode ? AppTheme.primaryDark : AppTheme.primaryLight)
                  : (isDarkMode ? AppTheme.cardDark : AppTheme.cardLight),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? (isDarkMode
                        ? AppTheme.primaryDark
                        : AppTheme.primaryLight)
                    : (isDarkMode ? AppTheme.borderDark : AppTheme.borderLight),
                width: 1,
              ),
            ),
            child: Text(
              category,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? Colors.white
                        : (isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  void _clearFilters() {
    setState(() {
      _dateRange = null;
      _amountRange = const RangeValues(0, 10000);
      _selectedCategories.clear();
      _transactionType = 'all';
    });
  }

  void _applyFilters() {
    final filters = <String, dynamic>{
      'dateRange': _dateRange,
      'amountRange': _amountRange,
      'categories': _selectedCategories,
      'type': _transactionType,
    };
    widget.onFiltersApplied(filters);
    Navigator.pop(context);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
