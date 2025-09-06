import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/biometric_auth_widget.dart';
import './widgets/login_form_widget.dart';
import './widgets/security_indicator_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isLoading = false;
  String? _errorMessage;
  int _failedAttempts = 0;
  bool _isAccountLocked = false;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Mock credentials for testing
  final Map<String, String> _mockCredentials = {
    'admin@expense.com': 'admin123',
    'user@expense.com': 'user123',
    'demo@expense.com': 'demo123',
  };

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // Load saved email if exists
    _loadSavedCredentials();
  }

  void _loadSavedCredentials() {
    // Simulate loading saved email
    setState(() {
      _emailController.text = 'demo@expense.com';
    });
  }

  Future<void> _handleLogin() async {
    if (_isAccountLocked) {
      _showErrorMessage(
          'Account is temporarily locked. Please try again later.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // Validate credentials
      if (_mockCredentials.containsKey(email) &&
          _mockCredentials[email] == password) {
        // Success - trigger haptic feedback
        HapticFeedback.lightImpact();

        // Navigate to dashboard
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        _failedAttempts++;

        if (_failedAttempts >= 3) {
          setState(() {
            _isAccountLocked = true;
          });
          _showErrorMessage(
              'Too many failed attempts. Account locked for security.');
        } else {
          _showErrorMessage(
              'Invalid email or password. ${3 - _failedAttempts} attempts remaining.');
        }

        // Shake animation for failed login
        _shakeController.forward().then((_) => _shakeController.reverse());
        HapticFeedback.heavyImpact();
      }
    } catch (e) {
      _showErrorMessage(
          'Login failed. Please check your connection and try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorMessage(String message) {
    setState(() {
      _errorMessage = message;
    });

    // Clear error after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _errorMessage = null;
        });
      }
    });
  }

  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Password'),
        content: Text(
            'Password reset functionality will be available soon. Please contact support for assistance.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleBiometricAuth() {
    if (_isAccountLocked) {
      _showErrorMessage(
          'Account is locked. Biometric authentication unavailable.');
      return;
    }

    // Simulate biometric authentication
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Biometric Authentication'),
        content: Text(
            'Biometric authentication will be available in the next update. Please use email and password for now.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleSignUp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sign Up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sign up functionality coming soon!'),
            SizedBox(height: 2.h),
            Text('Demo Credentials:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 1.h),
            ..._mockCredentials.entries
                .map((entry) => Padding(
                      padding: EdgeInsets.only(bottom: 0.5.h),
                      child: Text('${entry.key} / ${entry.value}',
                          style: TextStyle(
                              fontFamily: 'monospace', fontSize: 12.sp)),
                    ))
                .toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_shakeAnimation.value, 0),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 94.h),
                  child: Column(
                    children: [
                      SizedBox(height: 8.h),

                      // App Logo and Title
                      Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (isDark
                                      ? AppTheme.primaryDark
                                      : AppTheme.primaryLight)
                                  .withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: CustomIconWidget(
                            iconName: 'account_balance_wallet',
                            color: Colors.white,
                            size: 10.w,
                          ),
                        ),
                      ),
                      SizedBox(height: 3.h),

                      Text(
                        'ExpenseTracker',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.textPrimaryDark
                                  : AppTheme.textPrimaryLight,
                            ),
                      ),
                      SizedBox(height: 1.h),

                      Text(
                        'Manage your finances with confidence',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4.h),

                      // Security Indicator
                      const SecurityIndicatorWidget(),

                      // Error Message
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 1.5.h),
                          margin: EdgeInsets.only(bottom: 2.h),
                          decoration: BoxDecoration(
                            color: (isDark
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: (isDark
                                      ? AppTheme.warningDark
                                      : AppTheme.warningLight)
                                  .withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'error',
                                color: isDark
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight,
                                size: 4.w,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isDark
                                            ? AppTheme.warningDark
                                            : AppTheme.warningLight,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Login Form
                      LoginFormWidget(
                        emailController: _emailController,
                        passwordController: _passwordController,
                        isLoading: _isLoading,
                        onLogin: _handleLogin,
                        onForgotPassword: _handleForgotPassword,
                      ),

                      // Biometric Authentication
                      BiometricAuthWidget(
                        onBiometricPressed: _handleBiometricAuth,
                        isEnabled: !_isAccountLocked && !_isLoading,
                      ),

                      SizedBox(height: 4.h),

                      // Sign Up Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'New user? ',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppTheme.textSecondaryDark
                                      : AppTheme.textSecondaryLight,
                                ),
                          ),
                          GestureDetector(
                            onTap: _handleSignUp,
                            child: Text(
                              'Sign Up',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? AppTheme.primaryDark
                                        : AppTheme.primaryLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }
}
