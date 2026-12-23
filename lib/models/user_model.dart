import 'package:firebase_database/firebase_database.dart';

/// Stored values stay 'Admin' / 'User' as in Lab 6.
/// In this app Admin = librarian (Thủ thư), User = reader (Độc giả).
class UserRole {
  static const String admin = 'Admin';
  static const String user = 'User';

  static String label(String role) => role == admin ? 'Thủ thư' : 'Độc giả';
}

class UserStatus {
  static const String active = 'Active';
  static const String blocked = 'Blocked';
}

/// Profile stored at /users/{uid} in Realtime Database.
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String studentId; // library card number
  final String role; // 'Admin' or 'User'
  final String status; // 'Active' or 'Blocked'
  final String createdAt; // ISO-8601

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.studentId = '',
    this.role = UserRole.user,
    this.status = UserStatus.active,
    required this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isBlocked => status == UserStatus.blocked;

  factory UserModel.fromSnapshot(DataSnapshot snapshot) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    return UserModel.fromMap(snapshot.key ?? '', data);
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      role: data['role'] as String? ?? UserRole.user,
      status: data['status'] as String? ?? UserStatus.active,
      createdAt: data['createdAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'studentId': studentId,
      'role': role,
      'status': status,
      'createdAt': createdAt,
    };
  }

  /// createdAt formatted as dd/MM/yyyy HH:mm for display.
  String get createdAtLabel {
    final date = DateTime.tryParse(createdAt)?.toLocal();
    if (date == null) return createdAt;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
