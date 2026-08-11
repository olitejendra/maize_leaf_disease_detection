import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  final currentPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  bool isLoading = false;

  Future<void> changePassword() async {
    if (newPasswordCtrl.text != confirmPasswordCtrl.text) {
      _showMessage('New passwords do not match.');
      return;
    }

    if (newPasswordCtrl.text.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null || user.email == null) {
        throw Exception();
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPasswordCtrl.text.trim(),
      );

      await user.reauthenticateWithCredential(credential);

      await user.updatePassword(
        newPasswordCtrl.text.trim(),
      );

      if (!mounted) return;

      _showMessage('Password changed successfully.');

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Unable to change password. Check your current password.',
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    currentPasswordCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Password'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            TextField(
              controller: currentPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: newPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: confirmPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    isLoading ? null : changePassword,
                child: Text(
                  isLoading
                      ? 'Changing...'
                      : 'Change Password',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}