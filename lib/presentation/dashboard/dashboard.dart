import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart'; // Add this import

import '../../core/app_export.dart';
import '../../core/services/supabase_service.dart';
import './widgets/balance_card_widget.dart';
import './widgets/monthly_chart_widget.dart';
import './widgets/quick_action_buttons_widget.dart';
import './widgets/recent_transactions_widget.dart';
import './widgets/spending_summary_widget.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  late AnimationController _refreshController;
  bool _isRefreshing = false;
  int _selectedBottomIndex = 0;

  // No mock data
  List<Map<String, dynamic>> _allTransactions = [];

  // Computed property for weekly data
  List<Map<String, dynamic>> get _weeklyData {
    final now = DateTime.now();
    final List<Map<String, dynamic>> data = [];

    // Initialize last 7 days with 0 amount
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayName = _getDayName(date.weekday);

      // Calculate total expenses for this day
      double amount = 0;
      for (var transaction in _allTransactions) {
        if (transaction['type'] == 'expense') {
          final tDate = transaction['date'] as DateTime;
          if (tDate.year == date.year &&
              tDate.month == date.month &&
              tDate.day == date.day) {
            amount += (transaction['amount'] as num).toDouble();
          }
        }
      }

      data.add({
        "day": dayName,
        "amount": amount,
      });
    }

    return data;
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final transactions = await SupabaseService().getTransactions();
      setState(() {
        _allTransactions = transactions.map((t) {
          final newT = Map<String, dynamic>.from(t);
          newT['date'] = DateTime.parse(t['date']);
          newT['amount'] = (t['amount'] as num).toDouble();
          return newT;
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  double get _totalBalance {
    double balance = 0;
    for (var transaction in _allTransactions) {
      final amount = transaction['amount'] as double;
      final type = transaction['type'] as String;
      balance += type == 'income' ? amount : -amount;
    }
    return balance;
  }

  double get _totalSpent {
    return _allTransactions
        .where((t) => (t['type'] as String) == 'expense')
        .fold(0.0, (sum, t) => sum + (t['amount'] as double));
  }

  double get _remainingBudget {
    const monthlyBudget = 2000.0;
    return monthlyBudget - _totalSpent;
  }

  Map<String, double> get _categoryTotals {
    Map<String, double> totals = {};
    for (var transaction in _allTransactions) {
      if ((transaction['type'] as String) == 'expense') {
        final category = transaction['category'] as String;
        final amount = transaction['amount'] as double;
        totals[category] = (totals[category] ?? 0) + amount;
      }
    }
    return totals;
  }

  String get _topCategory {
    final totals = _categoryTotals;
    if (totals.isEmpty) return 'No expenses';
    return totals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double get _topCategoryAmount {
    final totals = _categoryTotals;
    if (totals.isEmpty) return 0.0;
    return totals.entries.reduce((a, b) => a.value > b.value ? a : b).value;
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    _refreshController.forward();

    _refreshController.forward();

    await _loadData();

    _refreshController.reverse();
    setState(() {
      _isRefreshing = false;
    });
  }

  void _handleTransactionTap(Map<String, dynamic> transaction) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTransactionDetailsSheet(transaction),
    );
  }

  void _handleTransactionLongPress(Map<String, dynamic> transaction) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildQuickActionsSheet(transaction),
    );
  }

  void _handleDayTap(int dayIndex) {
    if (dayIndex >= _weeklyData.length) return;
    final dayData = _weeklyData[dayIndex];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${dayData['day']}: \$${(dayData['amount'] as double).toStringAsFixed(2)} spent',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppTheme.lightTheme.primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BalanceCardWidget(
                totalBalance: _totalBalance,
                onToggleVisibility: () {
                  // Handle balance visibility toggle
                },
              ),
              QuickActionButtonsWidget(
                onAddIncome: () =>
                    Navigator.pushNamed(context, '/add-transaction'),
                onAddExpense: () =>
                    Navigator.pushNamed(context, '/add-transaction'),
              ),
              RecentTransactionsWidget(
                transactions: _allTransactions.take(5).toList(),
                onTransactionTap: _handleTransactionTap,
                onTransactionLongPress: _handleTransactionLongPress,
              ),
              SpendingSummaryWidget(
                totalSpent: _totalSpent,
                remainingBudget: _remainingBudget,
                topCategory: _topCategory,
                topCategoryAmount: _topCategoryAmount,
              ),
              MonthlyChartWidget(
                weeklyData: _weeklyData,
                onDayTap: _handleDayTap,
              ),
              SizedBox(height: 10.h), // Space for FAB
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.surfaceLight,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good morning!',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.textSecondaryLight,
            ),
          ),
          Text(
            'ExpenseTracker',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimaryLight,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: EdgeInsets.only(right: 4.w),
          child: Row(
            children: [
              Container(
                width: 2.w,
                height: 2.w,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryLight,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'Online',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondaryLight,
                ),
              ),
              SizedBox(width: 4.w),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/profile-settings'),
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color:
                        AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: 'person',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedBottomIndex,
        onTap: (index) {
          setState(() {
            _selectedBottomIndex = index;
          });

          switch (index) {
            case 0:
              // Already on dashboard
              break;
            case 1:
              Navigator.pushNamed(context, '/transaction-list');
              break;
            case 2:
              Navigator.pushNamed(context, '/analytics');
              break;
            case 3:
              Navigator.pushNamed(context, '/profile-settings');
              break;
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.cardLight,
        selectedItemColor: AppTheme.lightTheme.primaryColor,
        unselectedItemColor: AppTheme.textMutedLight,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
        ),
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'dashboard',
              color: _selectedBottomIndex == 0
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.textMutedLight,
              size: 24,
            ),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'receipt_long',
              color: _selectedBottomIndex == 1
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.textMutedLight,
              size: 24,
            ),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'analytics',
              color: _selectedBottomIndex == 2
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.textMutedLight,
              size: 24,
            ),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'person',
              color: _selectedBottomIndex == 3
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.textMutedLight,
              size: 24,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () => Navigator.pushNamed(context, '/add-transaction'),
      backgroundColor: AppTheme.lightTheme.primaryColor,
      child: CustomIconWidget(
        iconName: 'add',
        color: Colors.white,
        size: 28,
      ),
    );
  }

  Widget _buildTransactionDetailsSheet(Map<String, dynamic> transaction) {
    final isIncome = (transaction['type'] as String).toLowerCase() == 'income';
    final amount = transaction['amount'] as double;
    final category = transaction['category'] as String;
    final description = transaction['description'] as String? ?? '';
    final date = transaction['date'] as DateTime;

    return Container(
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: isIncome
                      ? AppTheme.secondaryLight.withValues(alpha: 0.1)
                      : AppTheme.warningLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CustomIconWidget(
                  iconName: _getCategoryIcon(category),
                  color: isIncome
                      ? AppTheme.secondaryLight
                      : AppTheme.warningLight,
                  size: 24,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                    Text(
                      '${isIncome ? '+' : '-'}\$${amount.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: isIncome
                            ? AppTheme.secondaryLight
                            : AppTheme.warningLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              'Description',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondaryLight,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppTheme.textPrimaryLight,
              ),
            ),
          ],
          SizedBox(height: 3.h),
          Text(
            'Date',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondaryLight,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSheet(Map<String, dynamic> transaction) {
    return Container(
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimaryLight,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                icon: 'edit',
                label: 'Edit',
                color: AppTheme.lightTheme.primaryColor,
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to edit transaction
                },
              ),
              _buildActionButton(
                icon: 'delete',
                label: 'Delete',
                color: AppTheme.warningLight,
                onTap: () {
                  Navigator.pop(context);
                  // Show delete confirmation
                },
              ),
              _buildActionButton(
                icon: 'content_copy',
                label: 'Duplicate',
                color: AppTheme.secondaryLight,
                onTap: () {
                  Navigator.pop(context);
                  // Duplicate transaction
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomIconWidget(
              iconName: icon,
              color: color,
              size: 24,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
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
}
