import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Error with a user-friendly Vietnamese message. Services throw it,
/// screens catch it and show [message].
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Runs a Realtime Database action and turns Firebase errors into
/// [AppException]. Auth errors pass through: AuthService maps them itself.
Future<T> guardFirebase<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseAuthException {
    rethrow;
  } on FirebaseException catch (e) {
    if (e.code == 'permission-denied') {
      throw const AppException(
        'Thao tác bị từ chối. Dữ liệu vừa thay đổi hoặc bạn không có quyền.',
      );
    }
    throw AppException('Lỗi cơ sở dữ liệu: ${e.message ?? e.code}');
  }
}
