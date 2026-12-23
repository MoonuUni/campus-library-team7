import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/ui_helpers.dart';
import '../home_shell.dart';
import 'login_screen.dart';

/// Root widget: keeps the user signed in across restarts via
/// authStateChanges(), then routes by role and status.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CenteredMessage(message: 'Đang khởi động...', loading: true);
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();

        // Key forces a fresh profile subscription when the account changes.
        return _RoleGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  final String uid;

  const _RoleGate({super.key, required this.uid});

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  late final Stream<UserModel?> _profileStream;
  bool _hadProfile = false;

  @override
  void initState() {
    super.initState();
    _profileStream =
        UserService.instance.getUserStream(widget.uid).map(_closeIfNoAccess);
  }

  /// A blocked or deleted user may be on a pushed screen (e.g. book detail).
  /// Pop back to this gate so the lock message is what they see.
  /// A missing profile only counts after one was seen: during registration
  /// the account exists a moment before its profile does.
  UserModel? _closeIfNoAccess(UserModel? profile) {
    final wasDeleted = profile == null && _hadProfile;
    if (profile != null) _hadProfile = true;
    if (wasDeleted || (profile?.isBlocked ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      });
    }
    return profile;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: _profileStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CenteredMessage(
            message: 'Không đọc được hồ sơ:\n${snapshot.error}',
            icon: Icons.error_outline,
            showSignOut: true,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CenteredMessage(message: 'Đang tải hồ sơ...', loading: true);
        }

        final profile = snapshot.data;
        if (profile == null) {
          // Right after registration the record may not exist yet.
          // If it stays like this, the profile was deleted by an admin.
          return const CenteredMessage(
            message: 'Đang tạo hồ sơ...\n'
                'Nếu màn hình này không đổi, hồ sơ có thể đã bị xóa.',
            loading: true,
            showSignOut: true,
          );
        }

        // Reacts in real time: an admin blocking this user kicks them here.
        if (profile.isBlocked) {
          return const CenteredMessage(
            message: 'Tài khoản của bạn đã bị khóa.\n'
                'Vui lòng liên hệ quản trị viên.',
            icon: Icons.block,
            showSignOut: true,
          );
        }

        return HomeShell(user: profile);
      },
    );
  }
}
