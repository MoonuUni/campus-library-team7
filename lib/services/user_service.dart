import 'package:firebase_database/firebase_database.dart';

import '../models/user_model.dart';

/// CRUD for user profiles in Realtime Database (/users/{uid}).
class UserService {
  UserService._();
  static final UserService instance = UserService._();

  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref('users');

  Future<void> createProfile(UserModel user) {
    return _usersRef.child(user.id).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final snapshot = await _usersRef.child(uid).get();
    if (!snapshot.exists || snapshot.value is! Map) return null;
    return UserModel.fromSnapshot(snapshot);
  }

  /// Realtime stream of a single profile (null if it does not exist).
  Stream<UserModel?> getUserStream(String uid) {
    return _usersRef.child(uid).onValue.map((event) {
      final snapshot = event.snapshot;
      if (!snapshot.exists || snapshot.value is! Map) return null;
      return UserModel.fromSnapshot(snapshot);
    });
  }

  /// Realtime stream of all profiles, newest first. Admin only (see rules).
  Stream<List<UserModel>> getAllUsersStream() {
    return _usersRef.onValue.map((event) {
      final users = event.snapshot.children
          .where((child) => child.value is Map)
          .map(UserModel.fromSnapshot)
          .toList();
      users.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return users;
    });
  }

  Future<void> updateProfile(
    String uid, {
    required String fullName,
    required String phone,
    required String studentId,
  }) {
    return _usersRef.child(uid).update({
      'fullName': fullName,
      'phone': phone,
      'studentId': studentId,
    });
  }

  Future<void> updateRole(String uid, String role) {
    return _usersRef.child(uid).update({'role': role});
  }

  Future<void> updateStatus(String uid, String status) {
    return _usersRef.child(uid).update({'status': status});
  }

  /// Removes the profile record only. Deleting the Firebase Auth account of
  /// another user requires the Admin SDK (server side), not the client SDK.
  Future<void> deleteUser(String uid) {
    return _usersRef.child(uid).remove();
  }
}
