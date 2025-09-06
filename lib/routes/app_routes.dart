import 'package:flutter/material.dart';
import '../presentation/transaction_list/transaction_list.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/dashboard/dashboard.dart';
import '../presentation/add_transaction/add_transaction.dart';
import '../presentation/profile_settings/profile_settings.dart';
import '../presentation/analytics/analytics.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String transactionList = '/transaction-list';
  static const String login = '/login-screen';
  static const String dashboard = '/dashboard';
  static const String addTransaction = '/add-transaction';
  static const String profileSettings = '/profile-settings';
  static const String analytics = '/analytics';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    transactionList: (context) => const TransactionList(),
    login: (context) => const LoginScreen(),
    dashboard: (context) => const Dashboard(),
    addTransaction: (context) => const AddTransaction(),
    profileSettings: (context) => const ProfileSettings(),
    analytics: (context) => const Analytics(),
    // TODO: Add your other routes here
  };
}
