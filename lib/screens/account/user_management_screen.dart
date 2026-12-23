import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../widgets/form_dialog.dart';
import '../../widgets/ui_helpers.dart';

enum _UserAction { edit, toggleRole, toggleStatus, delete }

/// Admin-only screen: realtime list of all users with CRUD and role control.
class UserManagementScreen extends StatefulWidget {
  final String currentUid;

  const UserManagementScreen({super.key, required this.currentUid});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _userService = UserService.instance;
  late final Stream<List<UserModel>> _usersStream;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _usersStream = _userService.getAllUsersStream();
  }

  Future<void> _run(Future<void> Function() action, String successMessage) async {
    try {
      await action();
      if (mounted) showSnack(context, successMessage);
    } catch (e) {
      if (mounted) showSnack(context, 'Thao tác thất bại: $e', isError: true);
    }
  }

  Future<void> _onAction(_UserAction action, UserModel user) async {
    switch (action) {
      case _UserAction.edit:
        final values = await showFormDialog(
          context,
          title: 'Sửa thông tin: ${user.email}',
          fields: [
            FieldSpec(
              label: 'Họ tên',
              initialValue: user.fullName,
              validator: (v) => validateRequired(v, 'họ tên'),
            ),
            FieldSpec(
              label: 'Số điện thoại',
              initialValue: user.phone,
              keyboardType: TextInputType.phone,
              validator: validatePhone,
            ),
            FieldSpec(
              label: 'Mã số sinh viên',
              initialValue: user.studentId,
              validator: (v) => validateRequired(v, 'mã số sinh viên'),
            ),
          ],
        );
        if (values == null) return;
        await _run(
          () => _userService.updateProfile(
            user.id,
            fullName: values[0],
            phone: values[1],
            studentId: values[2],
          ),
          'Đã cập nhật ${values[0]}',
        );

      case _UserAction.toggleRole:
        final newRole = user.isAdmin ? UserRole.user : UserRole.admin;
        await _run(
          () => _userService.updateRole(user.id, newRole),
          'Đã đổi vai trò ${user.fullName} thành ${UserRole.label(newRole)}',
        );

      case _UserAction.toggleStatus:
        final newStatus =
            user.isBlocked ? UserStatus.active : UserStatus.blocked;
        await _run(
          () => _userService.updateStatus(user.id, newStatus),
          user.isBlocked
              ? 'Đã mở khóa ${user.fullName}'
              : 'Đã khóa ${user.fullName}',
        );

      case _UserAction.delete:
        final confirmed = await showConfirmDialog(
          context,
          title: 'Xóa người dùng',
          message: 'Xóa hồ sơ của "${user.fullName}" khỏi cơ sở dữ liệu?\n\n'
              'Lưu ý: tài khoản đăng nhập (Firebase Auth) vẫn còn, '
              'chỉ hồ sơ bị xóa.',
          confirmLabel: 'Xóa',
          destructive: true,
        );
        if (!confirmed) return;
        await _run(
          () => _userService.deleteUser(user.id),
          'Đã xóa ${user.fullName}',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý độc giả'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: () => signOutAndReset(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm theo tên hoặc email',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _usersStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Không tải được danh sách:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snapshot.data ?? [];
                final users = _query.isEmpty
                    ? all
                    : all
                        .where((u) =>
                            u.fullName.toLowerCase().contains(_query) ||
                            u.email.toLowerCase().contains(_query))
                        .toList();

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.group_off,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(all.isEmpty
                            ? 'Chưa có người dùng nào.'
                            : 'Không tìm thấy kết quả.'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: users.length,
                  itemBuilder: (context, index) => _UserCard(
                    user: users[index],
                    isSelf: users[index].id == widget.currentUid,
                    onAction: (action) => _onAction(action, users[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isSelf;
  final ValueChanged<_UserAction> onAction;

  const _UserCard({
    required this.user,
    required this.isSelf,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              user.isBlocked ? Colors.red.shade100 : Colors.blue.shade100,
          child: Icon(
            user.isBlocked
                ? Icons.block
                : (user.isAdmin ? Icons.shield : Icons.person),
            color: user.isBlocked ? Colors.red : Colors.blue,
          ),
        ),
        title: Text(
          isSelf ? '${user.fullName} (bạn)' : user.fullName,
          style: TextStyle(
            decoration: user.isBlocked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${user.email}\n'
          '${user.phone.isEmpty ? '—' : user.phone} • ${UserRole.label(user.role)} • ${user.status}',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<_UserAction>(
          onSelected: onAction,
          itemBuilder: (_) => [
            const PopupMenuItem(
              value: _UserAction.edit,
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Sửa thông tin'),
              ),
            ),
            // Admins cannot demote, block or delete themselves.
            if (!isSelf) ...[
              PopupMenuItem(
                value: _UserAction.toggleRole,
                child: ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: Text(user.isAdmin ? 'Chuyển thành Độc giả' : 'Chuyển thành Thủ thư'),
                ),
              ),
              PopupMenuItem(
                value: _UserAction.toggleStatus,
                child: ListTile(
                  leading: Icon(user.isBlocked ? Icons.lock_open : Icons.lock),
                  title: Text(user.isBlocked ? 'Mở khóa' : 'Khóa tài khoản'),
                ),
              ),
              const PopupMenuItem(
                value: _UserAction.delete,
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Xóa', style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
