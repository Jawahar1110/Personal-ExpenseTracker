import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/analytics_tab_view.dart';
import './widgets/date_range_selector.dart';
import './widgets/spending_summary_card.dart';

class Analytics extends StatefulWidget {
  const Analytics({Key? key}) : super(key: key);

  @override
  State<Analytics> createState() => _AnalyticsState();
}

class _AnalyticsState extends State<Analytics> {
  String _selectedDateRange = 'This Month';
  bool _isLoading = false;

  final List<Map<String, dynamic>> summaryData = [
    {
      "title": "Total Expenses",
      "amount": "\$1,285",
      "change": "+12.5%",
      "isPositive": false,
      "color": 0xFFFFFFFF,
    },
    {
      "title": "Total Income",
      "amount": "\$3,900",
      "change": "+8.2%",
      "isPositive": true,
      "color": 0xFFFFFFFF,
    },
    {
      "title": "Net Balance",
      "amount": "\$2,615",
      "change": "+15.8%",
      "isPositive": true,
      "color": 0xFFFFFFFF,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading ? _buildLoadingState() : _buildAnalyticsContent(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
      elevation: 0,
      title: Text(
        'Analytics',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
      ),
      actions: [
        IconButton(
          onPressed: _exportReport,
          icon: CustomIconWidget(
            iconName: 'file_download',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          tooltip: 'Export Report',
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(height: 2.h),
          Text(
            'Loading analytics...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsContent() {
    return Column(
      children: [
        SizedBox(height: 1.h),
        DateRangeSelector(
          selectedRange: _selectedDateRange,
          onRangeSelected: _onDateRangeSelected,
        ),
        SizedBox(height: 2.h),
        _buildSummaryCards(),
        SizedBox(height: 2.h),
        Expanded(
          child: AnalyticsTabView(
            selectedRange: _selectedDateRange,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Container(
      height: 12.h,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: summaryData.asMap().entries.map((entry) {
          final index = entry.key;
          final data = entry.value;

          return Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: index < summaryData.length - 1 ? 2.w : 0,
              ),
              child: SpendingSummaryCard(
                title: data["title"] as String,
                amount: data["amount"] as String,
                changePercentage: data["change"] as String,
                isPositive: data["isPositive"] as bool,
                cardColor: Color(data["color"] as int),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _onDateRangeSelected(String range) {
    if (range == 'Custom Range') {
      _showCustomDateRangePicker();
    } else {
      setState(() {
        _selectedDateRange = range;
        _isLoading = true;
      });

      // Simulate data loading
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      });
    }
  }

  void _showCustomDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppTheme.lightTheme.colorScheme.primary,
                  onPrimary: AppTheme.lightTheme.colorScheme.onPrimary,
                  surface: AppTheme.lightTheme.colorScheme.surface,
                  onSurface: AppTheme.lightTheme.colorScheme.onSurface,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = 'Custom Range';
        _isLoading = true;
      });

      // Simulate data loading for custom range
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      });
    }
  }

  void _exportReport() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Report',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                  ),
            ),
            SizedBox(height: 2.h),
            _buildExportOption(
              'PDF Report',
              'Complete analytics with charts and data tables',
              'picture_as_pdf',
              () => _exportToPDF(),
            ),
            SizedBox(height: 1.h),
            _buildExportOption(
              'Excel Spreadsheet',
              'Raw data for further analysis',
              'table_chart',
              () => _exportToExcel(),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildExportOption(
      String title, String subtitle, String iconName, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 12.sp,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          fontSize: 10.sp,
                        ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _exportToPDF() {
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'PDF report exported successfully',
          style: TextStyle(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            fontSize: 12.sp,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'View',
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            // Open PDF viewer or file manager
          },
        ),
      ),
    );
  }

  void _exportToExcel() {
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Excel file exported successfully',
          style: TextStyle(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            fontSize: 12.sp,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'Open',
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            // Open Excel file or file manager
          },
        ),
      ),
    );
  }
}
