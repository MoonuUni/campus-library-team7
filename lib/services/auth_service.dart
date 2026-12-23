import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_exception.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService.instance;

  User? get currentUser => _auth.currentUser;

  /// Emits on sign-in / sign-out; also restores the session on app start.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Creates the Auth account, then the profile at /users/{uid}.
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String studentId,
  }) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(fullName);
      await _userService.createProfile(UserModel(
        id: user.uid,
        fullName: fullName,
        email: email,
        phone: phone,
        studentId: studentId,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ));
    });
  }

  Future<void> signIn({required String email, required String password}) {
    return _guard(() async {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    });
  }

  Future<void> resetPassword(String email) {
    return _guard(() => _auth.sendPasswordResetEmail(email: email));
  }

  Future<void> signOut() => _auth.signOut();

  /// Updates the display name in Auth and the profile in the database.
  Future<void> updateMyProfile({
    required String fullName,
    required String phone,
    required String studentId,
  }) {
    return _guard(() async {
      final user = _requireUser();
      await user.updateDisplayName(fullName);
      await _userService.updateProfile(
        user.uid,
        fullName: fullName,
        phone: phone,
        studentId: studentId,
      );
    });
  }

  /// Re-authenticates with the current password, then sets the new one.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _guard(() async {
      final user = _requireUser();
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    });
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null) throw AppException('Bạn chưa đăng nhập.');
    return user;
  }

  /// Runs [action] and converts Firebase errors into [AppException].
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await guardFirebase(action);
    } on FirebaseAuthException catch (e) {
      throw AppException(mapAuthError(e.code));
    }
  }
}

String mapAuthError(String code) {
  switch (code) {
    case 'weak-password':
      return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
    case 'email-already-in-use':
      return 'Email này đã được đăng ký.';
    case 'invalid-email':
      return 'Email không hợp lệ.';
    case 'user-not-found':
      return 'Không tìm thấy tài khoản với email này.';
    case 'wrong-password':
      return 'Sai mật khẩu.';
    // Newer Firebase projects (email enumeration protection) return this
    // instead of user-not-found / wrong-password.
    case 'invalid-credential':
    case 'INVALID_LOGIN_CREDENTIALS':
      return 'Email hoặc mật khẩu không đúng.';
    case 'user-disabled':
      return 'Tài khoản đã bị vô hiệu hóa.';
    case 'too-many-requests':
      return 'Thử quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.';
    case 'network-request-failed':
      return 'Không có kết nối mạng.';
    case 'requires-recent-login':
      return 'Vui lòng đăng nhập lại để thực hiện thao tác này.';
    case 'operation-not-allowed':
      return 'Phương thức Email/Password chưa được bật trong Firebase Console.';
    default:
      return 'Đã xảy ra lỗi ($code).';
  }
}
