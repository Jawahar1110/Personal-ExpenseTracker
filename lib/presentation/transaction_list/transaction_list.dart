import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/date_section_header_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_modal_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/transaction_card_widget.dart';

class TransactionList extends StatefulWidget {
  const TransactionList({Key? key}) : super(key: key);

  @override
  State<TransactionList> createState() => _TransactionListState();
}

class _TransactionListState extends State<TransactionList> {
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _audioRecorder = AudioRecorder();

  String _searchQuery = '';
  Map<String, dynamic> _activeFilters = {};
  List<String> _selectedTransactionIds = [];
  bool _isMultiSelectMode = false;
  bool _isLoading = false;
  bool _isListening = false;
  // Removed unused field _isRefreshing

  // Mock transaction data
  final List<Map<String, dynamic>> _allTransactions = [
    {
      "id": "1",
      "type": "expense",
      "amount": 45.50,
      "category": "Food",
      "description": "Lunch at Italian Restaurant",
      "date": DateTime.now().subtract(const Duration(hours: 2)),
      "notes": "Business lunch with client"
    },
    {
      "id": "2",
      "type": "income",
      "amount": 2500.00,
      "category": "Salary",
      "description": "Monthly Salary",
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "notes": "December salary payment"
    },
    {
      "id": "3",
      "type": "expense",
      "amount": 89.99,
      "category": "Shopping",
      "description": "Online Shopping - Electronics",
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "notes": "Wireless headphones"
    },
    {
      "id": "4",
      "type": "expense",
      "amount": 25.00,
      "category": "Travel",
      "description": "Uber Ride",
      "date": DateTime.now().subtract(const Duration(days: 2)),
      "notes": "Airport pickup"
    },
    {
      "id": "5",
      "type": "income",
      "amount": 750.00,
      "category": "Freelance",
      "description": "Web Development Project",
      "date": DateTime.now().subtract(const Duration(days: 2)),
      "notes": "Client payment for website"
    },
    {
      "id": "6",
      "type": "expense",
      "amount": 120.00,
      "category": "Bills",
      "description": "Electricity Bill",
      "date": DateTime.now().subtract(const Duration(days: 3)),
      "notes": "Monthly utility payment"
    },
    {
      "id": "7",
      "type": "expense",
      "amount": 35.75,
      "category": "Entertainment",
      "description": "Movie Tickets",
      "date": DateTime.now().subtract(const Duration(days: 3)),
      "notes": "Weekend movie with friends"
    },
    {
      "id": "8",
      "type": "expense",
      "amount": 65.00,
      "category": "Health",
      "description": "Doctor Consultation",
      "date": DateTime.now().subtract(const Duration(days: 4)),
      "notes": "Regular checkup"
    },
    {
      "id": "9",
      "type": "income",
      "amount": 200.00,
      "category": "Investment",
      "description": "Dividend Payment",
      "date": DateTime.now().subtract(const Duration(days: 5)),
      "notes": "Quarterly dividend from stocks"
    },
    {
      "id": "10",
      "type": "expense",
      "amount": 180.00,
      "category": "Education",
      "description": "Online Course Subscription",
      "date": DateTime.now().subtract(const Duration(days: 6)),
      "notes": "Annual subscription renewal"
    },
  ];

  List<Map<String, dynamic>> _filteredTransactions = [];
  Map<String, List<Map<String, dynamic>>> _groupedTransactions = {};

  @override
  void initState() {
    super.initState();
    _filteredTransactions = List.from(_allTransactions);
    _groupTransactionsByDate();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _groupTransactionsByDate() {
    _groupedTransactions.clear();
    for (var transaction in _filteredTransactions) {
      final date = transaction['date'] as DateTime;
      final dateKey =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      if (!_groupedTransactions.containsKey(dateKey)) {
        _groupedTransactions[dateKey] = [];
      }
      _groupedTransactions[dateKey]!.add(transaction);
    }

    // Sort dates in descending order
    final sortedKeys = _groupedTransactions.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    final sortedMap = <String, List<Map<String, dynamic>>>{};
    for (final key in sortedKeys) {
      sortedMap[key] = _groupedTransactions[key]!;
    }
    _groupedTransactions = sortedMap;
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreTransactions();
    }
  }

  Future<void> _loadMoreTransactions() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    // Simulate loading delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isLoading = false);
  }

  Future<void> _refreshTransactions() async {
    // Removed _isRefreshing state management as it's not used by UI widgets directly.
    // The RefreshIndicator handles its own visual state.
    // setState(() => _isRefreshing = true);

    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      // _isRefreshing = false;
      _filteredTransactions = List.from(_allTransactions);
    });
    _groupTransactionsByDate();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _filterTransactions();
    });
  }

  Future<void> _startVoiceSearch() async {
    if (_isListening) {
      await _stopVoiceSearch();
      return;
    }

    final hasPermission = await Permission.microphone.request().isGranted;
    if (!hasPermission) return;

    try {
      setState(() => _isListening = true);

      if (await _audioRecorder.hasPermission()) {
        await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.wav),
            path: 'temp_audio.wav');

        // Simulate voice recognition after 3 seconds
        await Future.delayed(const Duration(seconds: 3));
        await _stopVoiceSearch();

        // Simulate voice search result
        setState(() {
          _searchQuery = 'food';
          _filterTransactions();
        });
      }
    } catch (e) {
      setState(() => _isListening = false);
    }
  }

  Future<void> _stopVoiceSearch() async {
    try {
      await _audioRecorder.stop();
    } catch (e) {
      // Handle error silently
    } finally {
      setState(() => _isListening = false);
    }
  }

  void _filterTransactions() {
    _filteredTransactions = _allTransactions.where((transaction) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        final description =
            (transaction['description'] as String).toLowerCase();
        final category = (transaction['category'] as String).toLowerCase();
        if (!description.contains(searchLower) &&
            !category.contains(searchLower)) {
          return false;
        }
      }

      // Date range filter
      if (_activeFilters['dateRange'] != null) {
        final dateRange = _activeFilters['dateRange'] as DateTimeRange;
        final transactionDate = transaction['date'] as DateTime;
        if (transactionDate.isBefore(dateRange.start) ||
            transactionDate.isAfter(dateRange.end)) {
          return false;
        }
      }

      // Amount range filter
      if (_activeFilters['amountRange'] != null) {
        final amountRange = _activeFilters['amountRange'] as RangeValues;
        final amount = (transaction['amount'] as num).toDouble();
        if (amount < amountRange.start || amount > amountRange.end) {
          return false;
        }
      }

      // Category filter
      if (_activeFilters['categories'] != null &&
          (_activeFilters['categories'] as List).isNotEmpty) {
        final categories = _activeFilters['categories'] as List<String>;
        if (!categories.contains(transaction['category'])) {
          return false;
        }
      }

      // Transaction type filter
      if (_activeFilters['type'] != null && _activeFilters['type'] != 'all') {
        if (transaction['type'] != _activeFilters['type']) {
          return false;
        }
      }

      return true;
    }).toList();

    _groupTransactionsByDate();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterModalWidget(
        currentFilters: _activeFilters,
        onFiltersApplied: (filters) {
          setState(() {
            _activeFilters = filters;
            _filterTransactions();
          });
        },
      ),
    );
  }

  void _toggleTransactionSelection(String transactionId) {
    setState(() {
      if (_selectedTransactionIds.contains(transactionId)) {
        _selectedTransactionIds.remove(transactionId);
        if (_selectedTransactionIds.isEmpty) {
          _isMultiSelectMode = false;
        }
      } else {
        _selectedTransactionIds.add(transactionId);
        _isMultiSelectMode = true;
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedTransactionIds.clear();
      _isMultiSelectMode = false;
    });
  }

  void _deleteSelectedTransactions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transactions'),
        content: Text(
            'Are you sure you want to delete ${_selectedTransactionIds.length} transaction(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _allTransactions.removeWhere((transaction) =>
                    _selectedTransactionIds.contains(transaction['id']));
                _filterTransactions();
                _clearSelection();
              });
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _exportSelectedTransactions() {
    // Simulate export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text('Exported ${_selectedTransactionIds.length} transaction(s)'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {},
        ),
      ),
    );
    _clearSelection();
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_activeFilters['dateRange'] != null) count++;
    if (_activeFilters['categories'] != null &&
        (_activeFilters['categories'] as List).isNotEmpty) count++;
    if (_activeFilters['type'] != null && _activeFilters['type'] != 'all')
      count++;
    if (_activeFilters['amountRange'] != null) {
      final range = _activeFilters['amountRange'] as RangeValues;
      if (range.start > 0 || range.end < 10000) count++;
    }
    return count;
  }

  double _calculateDayTotal(List<Map<String, dynamic>> transactions) {
    double total = 0;
    for (var transaction in transactions) {
      final amount = (transaction['amount'] as num).toDouble();
      final isExpense = (transaction['type'] as String) == 'expense';
      total += isExpense ? -amount : amount;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final activeFilterCount = _getActiveFilterCount();

    return Scaffold(
      backgroundColor:
          isDarkMode ? AppTheme.surfaceDark : AppTheme.surfaceLight,
      appBar: AppBar(
        title: _isMultiSelectMode
            ? Text('${_selectedTransactionIds.length} selected')
            : const Text('Transactions'),
        leading: _isMultiSelectMode
            ? IconButton(
                onPressed: _clearSelection,
                icon: CustomIconWidget(
                  iconName: 'close',
                  color: isDarkMode
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                  size: 6.w,
                ),
              )
            : null,
        actions: _isMultiSelectMode
            ? [
                IconButton(
                  onPressed: _exportSelectedTransactions,
                  icon: CustomIconWidget(
                    iconName: 'file_download',
                    color: isDarkMode
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                    size: 6.w,
                  ),
                ),
                IconButton(
                  onPressed: _deleteSelectedTransactions,
                  icon: CustomIconWidget(
                    iconName: 'delete',
                    color: isDarkMode
                        ? AppTheme.warningDark
                        : AppTheme.warningLight,
                    size: 6.w,
                  ),
                ),
              ]
            : [
                Stack(
                  children: [
                    IconButton(
                      onPressed: _showFilterModal,
                      icon: CustomIconWidget(
                        iconName: 'filter_list',
                        color: isDarkMode
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                        size: 6.w,
                      ),
                    ),
                    if (activeFilterCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: EdgeInsets.all(1.w),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? AppTheme.warningDark
                                : AppTheme.warningLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: BoxConstraints(
                            minWidth: 4.w,
                            minHeight: 4.w,
                          ),
                          child: Text(
                            activeFilterCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
      ),
      body: Column(
        children: [
          // Search Bar
          SearchBarWidget(
            searchQuery: _searchQuery,
            onSearchChanged: _onSearchChanged,
            onVoiceSearch: _startVoiceSearch,
            isListening: _isListening,
          ),

          // Transaction List
          Expanded(
            child: _filteredTransactions.isEmpty
                ? EmptyStateWidget(
                    title: _searchQuery.isNotEmpty || activeFilterCount > 0
                        ? 'No transactions found'
                        : 'No transactions yet',
                    subtitle: _searchQuery.isNotEmpty || activeFilterCount > 0
                        ? 'Try adjusting your search or filters to find what you\'re looking for.'
                        : 'Start tracking your expenses and income by adding your first transaction.',
                    buttonText: _searchQuery.isNotEmpty || activeFilterCount > 0
                        ? 'Clear Filters'
                        : 'Add First Transaction',
                    isSearchResult:
                        _searchQuery.isNotEmpty || activeFilterCount > 0,
                    onButtonPressed: _searchQuery.isNotEmpty ||
                            activeFilterCount > 0
                        ? () {
                            setState(() {
                              _searchQuery = '';
                              _activeFilters.clear();
                              _filterTransactions();
                            });
                          }
                        : () =>
                            Navigator.pushNamed(context, '/add-transaction'),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshTransactions,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount:
                          _groupedTransactions.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _groupedTransactions.length) {
                          return Container(
                            padding: EdgeInsets.all(4.w),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final dateKey =
                            _groupedTransactions.keys.elementAt(index);
                        final transactions = _groupedTransactions[dateKey]!;
                        final date = DateTime.parse(dateKey);
                        final dayTotal = _calculateDayTotal(transactions);

                        return Column(
                          children: [
                            DateSectionHeaderWidget(
                              date: date,
                              totalAmount: dayTotal,
                              transactionCount: transactions.length,
                            ),
                            ...transactions.map((transaction) {
                              final transactionId = transaction['id'] as String;
                              final isSelected = _selectedTransactionIds
                                  .contains(transactionId);

                              return TransactionCardWidget(
                                transaction: transaction,
                                isSelected: isSelected,
                                onTap: () {
                                  if (_isMultiSelectMode) {
                                    _toggleTransactionSelection(transactionId);
                                  } else {
                                    // Navigate to transaction details
                                  }
                                },
                                onEdit: () {
                                  Navigator.pushNamed(
                                      context, '/add-transaction');
                                },
                                onDuplicate: () {
                                  setState(() {
                                    final newTransaction =
                                        Map<String, dynamic>.from(transaction);
                                    newTransaction['id'] = DateTime.now()
                                        .millisecondsSinceEpoch
                                        .toString();
                                    newTransaction['date'] = DateTime.now();
                                    _allTransactions.insert(0, newTransaction);
                                    _filterTransactions();
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Transaction duplicated')),
                                  );
                                },
                                onShare: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Transaction shared')),
                                  );
                                },
                                onDelete: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete Transaction'),
                                      content: const Text(
                                          'Are you sure you want to delete this transaction?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              _allTransactions.removeWhere(
                                                  (t) =>
                                                      t['id'] == transactionId);
                                              _filterTransactions();
                                            });
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _isMultiSelectMode
          ? null
          : FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, '/add-transaction'),
              child: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 6.w,
              ),
            ),
    );
  }
}
