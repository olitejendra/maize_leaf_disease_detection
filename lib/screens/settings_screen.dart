import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ignore: unused_field
  static const Color primaryGreen = Color(0xFF1B4332);
  static const Color green = Color(0xFF2D6A4F);
  static const Color lightBg = Color(0xFFF7FAF4);

  static const String _notificationPreferenceKey =
      'notifications_enabled';

  bool _notificationsEnabled = true;
  bool _isLoggingOut = false;
  bool _isSendingPasswordReset = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  Future<void> _loadNotificationPreference() async {
    final preferences = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _notificationsEnabled =
          preferences.getBool(_notificationPreferenceKey) ?? true;
    });
  }

  Future<void> _updateNotificationPreference(bool value) async {
    setState(() {
      _notificationsEnabled = value;
    });

    final preferences = await SharedPreferences.getInstance();

    await preferences.setBool(
      _notificationPreferenceKey,
      value,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Notifications enabled.'
              : 'Notifications disabled.',
        ),
      ),
    );
  }

  Future<void> _sendPasswordResetEmail() async {
    if (_isSendingPasswordReset) return;

    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (email == null || email.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No email address is available for this account.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change Password'),
        content: Text(
          'A password-reset link will be sent to:\n\n$email',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send Email'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isSendingPasswordReset = true;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Password-reset email sent to $email.',
          ),
          backgroundColor: green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message =
          e.message ?? 'Unable to send password-reset email.';

      if (e.code == 'too-many-requests') {
        message =
            'Too many requests. Please wait before trying again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to send password-reset email: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingPasswordReset = false;
        });
      }
    }
  }

  void _showLanguageInformation() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Language'),
        content: const Text(
          'MaizeScan currently supports English only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showUnavailableMessage(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature has not been added yet.',
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.eco_rounded,
              color: green,
            ),
            SizedBox(width: 10),
            Text('About MaizeScan'),
          ],
        ),
        content: const Text(
          'MaizeScan is an AI-powered maize leaf disease '
          'detection application. It allows users to scan '
          'maize leaves, receive disease predictions, view '
          'treatment suggestions, and save scan reports.',
          style: TextStyle(
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
          'Are you sure you want to logout from MaizeScan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to logout: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.white,
          ),
          onPressed: _isLoggingOut
              ? null
              : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const _SettingsSectionTitle(
              title: 'Preferences',
            ),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.notifications_rounded,
              title: 'Notifications',
              subtitle: _notificationsEnabled
                  ? 'Notifications are enabled'
                  : 'Notifications are disabled',
              onTap: () {
                _updateNotificationPreference(
                  !_notificationsEnabled,
                );
              },
              trailing: Switch(
                value: _notificationsEnabled,
                activeThumbColor: green,
                onChanged: _updateNotificationPreference,
              ),
            ),
            _SettingTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'Application language',
              onTap: _showLanguageInformation,
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'English',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _SettingsSectionTitle(
              title: 'Account',
            ),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.lock_rounded,
              title: 'Change Password',
              subtitle: 'Receive a password-reset email',
              onTap: _isSendingPasswordReset
                  ? null
                  : _sendPasswordResetEmail,
              trailing: _isSendingPasswordReset
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
            ),
            const SizedBox(height: 12),
            const _SettingsSectionTitle(
              title: 'Legal & Information',
            ),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.privacy_tip_rounded,
              title: 'Privacy Policy',
              subtitle: 'How user data is handled',
              onTap: () {
                _showUnavailableMessage('Privacy Policy');
              },
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
              ),
            ),
            _SettingTile(
              icon: Icons.description_rounded,
              title: 'Terms & Conditions',
              subtitle: 'Application usage terms',
              onTap: () {
                _showUnavailableMessage(
                  'Terms and Conditions',
                );
              },
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
              ),
            ),
            _SettingTile(
              icon: Icons.info_rounded,
              title: 'About MaizeScan',
              subtitle: 'Application information',
              onTap: _showAboutDialog,
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed:
                    _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const SizedBox(
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.logout_rounded),
                label: Text(
                  _isLoggingOut
                      ? 'Logging out...'
                      : 'Logout',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      Colors.redAccent.withValues(
                    alpha: 0.6,
                  ),
                  disabledForegroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  final String title;

  const _SettingsSectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF1B4332),
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.trailing,
    this.subtitle,
    this.onTap,
  });

  static const Color green = Color(0xFF2D6A4F);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      const Color(0xFFE8F5E9),
                  child: Icon(
                    icon,
                    color: green,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B4332),
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}