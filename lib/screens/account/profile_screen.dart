import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/theme_controller.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/form_dialog.dart';
import '../../widgets/ui_helpers.dart';

/// Shows the signed-in user's profile in real time from the database.
class ProfileScreen extends StatefulWidget {
  final String uid;

  const ProfileScreen({super.key, required this.uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Stream<UserModel?> _profileStream;

  @override
  void initState() {
    super.initState();
    _profileStream = UserService.instance.getUserStream(widget.uid);
  }

  Future<void> _editProfile(UserModel profile) async {
    final values = await showFormDialog(
      context,
      title: 'Cập nhật thông tin',
      fields: [
        FieldSpec(
          label: 'Họ tên',
          initialValue: profile.fullName,
          validator: (v) => validateRequired(v, 'họ tên'),
        ),
        FieldSpec(
          label: 'Số điện thoại',
          initialValue: profile.phone,
          keyboardType: TextInputType.phone,
          validator: validatePhone,
        ),
        FieldSpec(
          label: 'Mã số sinh viên',
          initialValue: profile.studentId,
          validator: (v) => validateRequired(v, 'mã số sinh viên'),
        ),
      ],
    );
    if (values == null) return;

    try {
      await AuthService.instance.updateMyProfile(
        fullName: values[0],
        phone: values[1],
        studentId: values[2],
      );
      if (mounted) showSnack(context, 'Đã cập nhật thông tin');
    } on AppException catch (e) {
      if (mounted) showSnack(context, e.message, isError: true);
    }
  }

  Future<void> _changePassword() async {
    String newPassword = '';
    final values = await showFormDialog(
      context,
      title: 'Đổi mật khẩu',
      confirmLabel: 'Đổi',
      fields: [
        const FieldSpec(
          label: 'Mật khẩu hiện tại',
          obscure: true,
          validator: validatePassword,
        ),
        FieldSpec(
          label: 'Mật khẩu mới',
          obscure: true,
          validator: (v) {
            newPassword = v ?? '';
            return validatePassword(v);
          },
        ),
        FieldSpec(
          label: 'Nhập lại mật khẩu mới',
          obscure: true,
          validator: (v) =>
              v != newPassword ? 'Mật khẩu nhập lại không khớp' : null,
        ),
      ],
    );
    if (values == null) return;

    try {
      await AuthService.instance.changePassword(
        currentPassword: values[0],
        newPassword: values[1],
      );
      if (mounted) showSnack(context, 'Đổi mật khẩu thành công');
    } on AppException catch (e) {
      if (mounted) showSnack(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ của tôi'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () => signOutAndReset(context),
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: _profileStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          final profile = snapshot.data;
          if (profile == null) {
            return const Center(child: Text('Không tìm thấy hồ sơ.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  child: Text(
                    profile.fullName.isNotEmpty
                        ? profile.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  profile.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 4),
              Center(child: RoleChip(role: profile.role)),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _infoTile(Icons.email_outlined, 'Email', profile.email),
                    _infoTile(
                        Icons.badge_outlined, 'Mã số sinh viên', profile.studentId),
                    _infoTile(Icons.phone, 'Số điện thoại', profile.phone),
                    _infoTile(Icons.verified_user, 'Trạng thái', profile.status),
                    _infoTile(
                        Icons.calendar_today, 'Ngày tạo', profile.createdAtLabel),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Consumer<ThemeController>(
                builder: (context, theme, _) => SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Giao diện tối'),
                  value: theme.isDark,
                  onChanged: theme.setDark,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _editProfile(profile),
                icon: const Icon(Icons.edit),
                label: const Text('Cập nhật thông tin'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _changePassword,
                icon: const Icon(Icons.lock_reset),
                label: const Text('Đổi mật khẩu'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value.isEmpty ? '—' : value),
    );
  }
}

class RoleChip extends StatelessWidget {
  final String role;

  const RoleChip({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == UserRole.admin;
    return Chip(
      avatar: Icon(
        isAdmin ? Icons.shield : Icons.person,
        size: 18,
        color: isAdmin ? Colors.deepPurple : Colors.blueGrey,
      ),
      label: Text(UserRole.label(role)),
      visualDensity: VisualDensity.compact,
    );
  }
}
