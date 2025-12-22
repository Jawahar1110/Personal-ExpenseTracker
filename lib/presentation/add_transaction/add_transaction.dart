import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/supabase_service.dart';
import './widgets/amount_input_field.dart';
import './widgets/category_selector.dart';
import './widgets/date_picker_field.dart';
import './widgets/description_field.dart';
import './widgets/location_toggle.dart';
import './widgets/receipt_scanner.dart';
import './widgets/transaction_type_toggle.dart';

class AddTransaction extends StatefulWidget {
  const AddTransaction({super.key});

  @override
  State<AddTransaction> createState() => _AddTransactionState();
}

class _AddTransactionState extends State<AddTransaction> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isExpense = true;
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLocationEnabled = false;
  String? _currentLocation;
  String? _amountError;
  bool _isLoading = false;

  // Mock data for categories
  final List<Map<String, dynamic>> _expenseCategories = [
    {"name": "Food", "icon": "restaurant"},
    {"name": "Travel", "icon": "directions_car"},
    {"name": "Shopping", "icon": "shopping_bag"},
    {"name": "Bills", "icon": "receipt_long"},
    {"name": "Entertainment", "icon": "movie"},
    {"name": "Health", "icon": "local_hospital"},
    {"name": "Education", "icon": "school"},
    {"name": "Groceries", "icon": "local_grocery_store"},
    {"name": "Gas", "icon": "local_gas_station"},
    {"name": "Coffee", "icon": "local_cafe"},
    {"name": "Clothing", "icon": "checkroom"},
    {"name": "Electronics", "icon": "devices"},
  ];

  final List<Map<String, dynamic>> _incomeCategories = [
    {"name": "Salary", "icon": "work"},
    {"name": "Freelance", "icon": "laptop_mac"},
    {"name": "Investment", "icon": "trending_up"},
    {"name": "Gift", "icon": "card_giftcard"},
    {"name": "Bonus", "icon": "star"},
    {"name": "Refund", "icon": "money"},
    {"name": "Side Job", "icon": "handyman"},
    {"name": "Rental", "icon": "home"},
  ];

  final List<String> _recentDescriptions = [
    "Lunch at downtown cafe",
    "Grocery shopping",
    "Gas station fill-up",
    "Monthly subscription",
    "Coffee with friends",
  ];

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_validateAmount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _validateAmount() {
    final text = _amountController.text;
    if (text.isEmpty) {
      setState(() => _amountError = null);
      return;
    }

    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Please enter a valid amount');
    } else if (amount > 999999.99) {
      setState(() => _amountError = 'Amount cannot exceed \$999,999.99');
    } else {
      setState(() => _amountError = null);
    }
  }

  bool get _isFormValid {
    return _amountController.text.isNotEmpty &&
        _amountError == null &&
        _selectedCategory != null &&
        double.tryParse(_amountController.text) != null &&
        double.parse(_amountController.text) > 0;
  }

  void _onTransactionTypeToggle(bool isExpense) {
    setState(() {
      _isExpense = isExpense;
      _selectedCategory = null; // Reset category when switching type
    });
  }

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
  }

  void _onDateSelected(DateTime date) {
    setState(() => _selectedDate = date);
  }

  void _onLocationToggle(bool enabled) {
    setState(() {
      _isLocationEnabled = enabled;
      if (enabled) {
        _getCurrentLocation();
      } else {
        _currentLocation = null;
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    // Mock location - in real implementation, use geolocator package
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _currentLocation = "123 Main St, New York, NY";
    });
  }

  void _onReceiptScanned(String amount, String merchant) {
    setState(() {
      _amountController.text = amount;
      _descriptionController.text = merchant;
      // Auto-categorize based on merchant
      _selectedCategory = _getCategoryFromMerchant(merchant);
    });
  }

  String _getCategoryFromMerchant(String merchant) {
    final merchantLower = merchant.toLowerCase();
    if (merchantLower.contains('starbucks') ||
        merchantLower.contains('coffee')) {
      return 'Coffee';
    } else if (merchantLower.contains('mcdonald') ||
        merchantLower.contains('restaurant')) {
      return 'Food';
    } else if (merchantLower.contains('target') ||
        merchantLower.contains('walmart')) {
      return 'Shopping';
    } else if (merchantLower.contains('amazon')) {
      return 'Shopping';
    }
    return 'Shopping'; // Default category
  }

  void _openReceiptScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReceiptScanner(
          onReceiptScanned: _onReceiptScanned,
        ),
      ),
    );
  }

  Future<void> _saveTransaction() async {
    // The local variable 'transaction' is unused. It can be safely removed.
    // if (!_isFormValid) return;

    setState(() => _isLoading = true);

    // Haptic feedback
    HapticFeedback.lightImpact();

    // Simulate API call
    // await Future.delayed(const Duration(seconds: 1)); // Removed mock delay

    try {
      final transaction = {
        // "id" is auto-generated by Supabase
        "type": _isExpense ? "expense" : "income",
        "amount": double.parse(_amountController.text),
        "category": _selectedCategory ?? 'Uncategorized',
        "description": _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        "date": _selectedDate.toIso8601String(),
        "location": _isLocationEnabled ? _currentLocation : null,
        // "createdAt" is auto-generated by Supabase
      };
      
      await SupabaseService().addTransaction(transaction);
      
    } catch (e) {
       setState(() => _isLoading = false);
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving: $e')),
         );
       }
       return;
    }

    setState(() => _isLoading = false);

    if (mounted) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_isExpense ? 'Expense' : 'Income'} of \$${_amountController.text} added successfully!',
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Navigate back to dashboard
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'close',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add Transaction',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isFormValid && !_isLoading ? _saveTransaction : null,
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  )
                : Text(
                    'Save',
                    style: TextStyle(
                      color: _isFormValid
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Transaction Type Toggle
                TransactionTypeToggle(
                  isExpense: _isExpense,
                  onToggle: _onTransactionTypeToggle,
                ),

                SizedBox(height: 3.h),

                // Amount Input
                AmountInputField(
                  controller: _amountController,
                  isExpense: _isExpense,
                  errorText: _amountError,
                ),

                SizedBox(height: 3.h),

                // Category Selector
                CategorySelector(
                  selectedCategory: _selectedCategory,
                  onCategorySelected: _onCategorySelected,
                  categories:
                      _isExpense ? _expenseCategories : _incomeCategories,
                ),

                SizedBox(height: 3.h),

                // Date Picker
                DatePickerField(
                  selectedDate: _selectedDate,
                  onDateSelected: _onDateSelected,
                ),

                SizedBox(height: 3.h),

                // Description Field
                DescriptionField(
                  controller: _descriptionController,
                  recentDescriptions: _recentDescriptions,
                ),

                SizedBox(height: 3.h),

                // Receipt Scanner Button
                if (_isExpense) ...[
                  GestureDetector(
                    onTap: _openReceiptScanner,
                    child: Container(
                      width: double.infinity,
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const CustomIconWidget(
                            iconName: 'camera_alt',
                            color: AppTheme.primaryLight,
                            size: 24,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Scan Receipt',
                                  style: AppTheme.lightTheme.textTheme.bodyLarge
                                      ?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Auto-fill amount and merchant',
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme
                                        .onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const CustomIconWidget(
                            iconName: 'arrow_forward_ios',
                            color: AppTheme.primaryLight,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                ],

                // Location Toggle
                LocationToggle(
                  isLocationEnabled: _isLocationEnabled,
                  onToggle: _onLocationToggle,
                  currentLocation: _currentLocation,
                ),

                SizedBox(height: 4.h),

                // Save Button (Mobile)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _isFormValid && !_isLoading ? _saveTransaction : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid
                          ? (_isExpense
                              ? AppTheme.lightTheme.colorScheme.error
                              : AppTheme.lightTheme.colorScheme.secondary)
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Add ${_isExpense ? 'Expense' : 'Income'}',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
