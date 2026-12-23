import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/app_exception.dart';

/// Shared GET/POST helper: timeout, JSON decoding and network error messages.
class ApiClient {
  static const Duration _timeout = Duration(seconds: 15);

  static Future<dynamic> getJson(Uri uri, {Map<String, String>? headers}) {
    return _send(() => http.get(uri, headers: headers));
  }

  static Future<dynamic> postJson(Uri uri, Map<String, dynamic> body) {
    return _send(
      () => http.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  static Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException('Máy chủ trả về lỗi ${response.statusCode}.');
      }
      // Decode bytes as UTF-8 so Vietnamese text is never garbled.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SocketException {
      throw const AppException('Không có kết nối mạng.');
    } on TimeoutException {
      throw const AppException('Máy chủ phản hồi quá lâu. Vui lòng thử lại.');
    } on FormatException {
      throw const AppException('Dữ liệu trả về không đúng định dạng.');
    } on http.ClientException {
      throw const AppException('Không kết nối được tới máy chủ.');
    }
  }
}
