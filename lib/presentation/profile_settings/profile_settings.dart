import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/services/supabase_service.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/export_data_dialog_widget.dart';
import './widgets/logout_button_widget.dart';
import './widgets/settings_item_widget.dart';
import './widgets/settings_section_widget.dart';
import './widgets/toggle_settings_item_widget.dart';
import './widgets/user_profile_header_widget.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({super.key});

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  // Mock user data - Updated with real email from Supabase
  final Map<String, dynamic> _userData = {
    "id": 1,
    "name":
        "User", // Placeholder or fetch from a profiles table if you have one
    "email": SupabaseService().currentUser?.email ?? "No Email",
    "avatar":
        "https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400&h=400&fit=crop&crop=face",
    "accountCreated": "Jan 2024",
    "lastSync": "2 hours ago",
  };

  // Settings state
  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;
  String _selectedCurrency = "USD (\$)";
  String _selectedDateFormat = "MM/DD/YYYY";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Profile Settings',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).colorScheme.onSurface,
            size: 6.w,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 1.h),

            // User Profile Header
            UserProfileHeaderWidget(
              userName: _userData["name"] as String,
              userEmail: _userData["email"] as String,
              accountCreationDate: _userData["accountCreated"] as String,
              avatarUrl: _userData["avatar"] as String?,
              onEditProfile: _handleEditProfile,
            ),

            SizedBox(height: 2.h),

            // Account Settings Section
            SettingsSectionWidget(
              title: 'Account',
              children: [
                SettingsItemWidget(
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  iconName: 'person',
                  onTap: _handleEditProfile,
                ),
                SettingsItemWidget(
                  title: 'Change Password',
                  subtitle: 'Update your account password',
                  iconName: 'lock',
                  onTap: _handleChangePassword,
                ),
                ToggleSettingsItemWidget(
                  title: 'Biometric Authentication',
                  subtitle: _biometricEnabled
                      ? 'Face ID enabled'
                      : 'Enable Face ID/Touch ID',
                  iconName: 'fingerprint',
                  value: _biometricEnabled,
                  onChanged: _handleBiometricToggle,
                  showDivider: false,
                ),
              ],
            ),

            // Preferences Section
            SettingsSectionWidget(
              title: 'Preferences',
              children: [
                SettingsItemWidget(
                  title: 'Currency',
                  subtitle: _selectedCurrency,
                  iconName: 'attach_money',
                  onTap: _handleCurrencySelection,
                ),
                SettingsItemWidget(
                  title: 'Date Format',
                  subtitle: _selectedDateFormat,
                  iconName: 'calendar_today',
                  onTap: _handleDateFormatSelection,
                ),
                ToggleSettingsItemWidget(
                  title: 'Push Notifications',
                  subtitle: _notificationsEnabled ? 'Enabled' : 'Disabled',
                  iconName: 'notifications',
                  value: _notificationsEnabled,
                  onChanged: _handleNotificationToggle,
                  showDivider: false,
                ),
              ],
            ),

            // Data Management Section
            SettingsSectionWidget(
              title: 'Data Management',
              children: [
                SettingsItemWidget(
                  title: 'Export Data',
                  subtitle: 'Download your financial data',
                  iconName: 'download',
                  onTap: _handleExportData,
                ),
                SettingsItemWidget(
                  title: 'Backup & Sync',
                  subtitle: 'Last sync: ${_userData["lastSync"]}',
                  iconName: 'cloud_sync',
                  onTap: _handleBackupSync,
                ),
                SettingsItemWidget(
                  title: 'Clear Cache',
                  subtitle: 'Free up storage space',
                  iconName: 'delete_sweep',
                  onTap: _handleClearCache,
                  showDivider: false,
                ),
              ],
            ),

            // Support Section
            SettingsSectionWidget(
              title: 'Support',
              children: [
                SettingsItemWidget(
                  title: 'Help Center',
                  subtitle: 'Get help and support',
                  iconName: 'help',
                  onTap: _handleHelpCenter,
                ),
                SettingsItemWidget(
                  title: 'Contact Us',
                  subtitle: 'Send feedback or report issues',
                  iconName: 'mail',
                  onTap: _handleContactUs,
                ),
                SettingsItemWidget(
                  title: 'Privacy Policy',
                  subtitle: 'View our privacy policy',
                  iconName: 'privacy_tip',
                  onTap: _handlePrivacyPolicy,
                  showDivider: false,
                ),
              ],
            ),

            SizedBox(height: 2.h),

            // Logout Button
            LogoutButtonWidget(
              onLogout: _handleLogout,
            ),

            SizedBox(height: 2.h),

            // App Version Footer
            Container(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Column(
                children: [
                  Text(
                    'ExpenseTracker',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'Version 1.0.0 (Build 100)',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _handleEditProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Edit Profile feature coming soon'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleChangePassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Change Password feature coming soon'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleBiometricToggle(bool value) {
    setState(() {
      _biometricEnabled = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Biometric authentication enabled'
              : 'Biometric authentication disabled',
        ),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
    );
  }

  void _handleCurrencySelection() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final currencies = [
          "USD (\$)",
          "EUR (€)",
          "GBP (£)",
          "JPY (¥)",
          "CAD (C\$)",
          "AUD (A\$)",
        ];

        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Select Currency',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: 2.h),
              ...currencies.map((currency) => ListTile(
                    title: Text(currency),
                    trailing: _selectedCurrency == currency
                        ? CustomIconWidget(
                            iconName: 'check',
                            color: Theme.of(context).colorScheme.primary,
                            size: 5.w,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedCurrency = currency;
                      });
                      Navigator.pop(context);
                    },
                  )),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  void _handleDateFormatSelection() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final dateFormats = [
          "MM/DD/YYYY",
          "DD/MM/YYYY",
          "YYYY-MM-DD",
          "DD-MM-YYYY",
        ];

        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Select Date Format',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: 2.h),
              ...dateFormats.map((format) => ListTile(
                    title: Text(format),
                    trailing: _selectedDateFormat == format
                        ? CustomIconWidget(
                            iconName: 'check',
                            color: Theme.of(context).colorScheme.primary,
                            size: 5.w,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedDateFormat = format;
                      });
                      Navigator.pop(context);
                    },
                  )),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  void _handleNotificationToggle(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value ? 'Notifications enabled' : 'Notifications disabled',
        ),
        backgroundColor: Theme.of(context).colorScheme.secondary,
      ),
    );
  }

  void _handleExportData() {
    showDialog(
      context: context,
      builder: (context) => ExportDataDialogWidget(
        onExport: (format, dateRange) {
          _exportData(format, dateRange);
        },
      ),
    );
  }

  void _exportData(String format, DateTimeRange dateRange) {
    // Simulate export process
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting data as $format...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );

    // Simulate successful export after delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data exported successfully as $format'),
            backgroundColor: Theme.of(context).colorScheme.secondary,
          ),
        );
      }
    });
  }

  void _handleBackupSync() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Syncing data...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );

    // Simulate sync process
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _userData["lastSync"] = "Just now";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Data synced successfully'),
            backgroundColor: Theme.of(context).colorScheme.secondary,
          ),
        );
      }
    });
  }

  void _handleClearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'delete_sweep',
              color: Theme.of(context).colorScheme.error,
              size: 6.w,
            ),
            SizedBox(width: 2.w),
            const Text('Clear Cache'),
          ],
        ),
        content: const Text(
          'This will clear all cached data and free up storage space. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cache cleared successfully'),
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _handleHelpCenter() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening Help Center...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleContactUs() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening Contact form...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handlePrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Opening Privacy Policy...'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _handleLogout() {
    // Navigate to login screen
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login-screen',
      (route) => false,
    );
  }
}
