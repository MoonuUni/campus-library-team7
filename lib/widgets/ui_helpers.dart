import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../services/auth_service.dart';

void showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : null,
    ));
}

/// Runs a button action and reports the result in a SnackBar.
/// Returns true when it succeeded.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  required String success,
}) async {
  try {
    await action();
    if (context.mounted) showSnack(context, success);
    return true;
  } on AppException catch (e) {
    if (context.mounted) showSnack(context, e.message, isError: true);
  } on UnimplementedError catch (e) {
    // Base code only: this part still has a TODO.
    if (context.mounted) {
      showSnack(context, 'Chưa làm: ${e.message}', isError: true);
    }
  }
  return false;
}

/// Signs out and closes any pushed screens so AuthGate shows LoginScreen.
Future<void> signOutAndReset(BuildContext context) async {
  Navigator.of(context).popUntil((route) => route.isFirst);
  await AuthService.instance.signOut();
}

String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Vui lòng nhập email';
  if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(text)) {
    return 'Email không hợp lệ';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
  if (value.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
  return null;
}

String? validateRequired(String? value, String field) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập $field';
  return null;
}

String? validatePhone(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Vui lòng nhập số điện thoại';
  if (!RegExp(r'^0\d{9}$').hasMatch(text)) {
    return 'Số điện thoại gồm 10 chữ số, bắt đầu bằng 0';
  }
  return null;
}

/// Full-screen loading/message view with an optional sign-out button.
class CenteredMessage extends StatelessWidget {
  final String message;
  final bool loading;
  final IconData? icon;
  final bool showSignOut;

  const CenteredMessage({
    super.key,
    required this.message,
    this.loading = false,
    this.icon,
    this.showSignOut = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading) const CircularProgressIndicator(),
              if (icon != null) Icon(icon, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              if (showSignOut) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => signOutAndReset(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Đăng xuất'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
