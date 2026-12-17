import 'dart:convert';

import 'package:http/http.dart' as http;

/// Layanan komunikasi opsional ke backend Laravel (`http://127.0.0.1:8000/api`)
/// dengan fallback aman ke mode demo lokal bila server belum dijalankan.
class AdminApiService {
  final http.Client _client;

  AdminApiService({http.Client? client}) : _client = client ?? http.Client();

  String _rootFromApi(String baseUrl) {
    final cleaned = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.endsWith('/api')) {
      return cleaned.substring(0, cleaned.length - 4);
    }
    return cleaned;
  }

  /// Uji koneksi kesehatan Laravel (`/up`).
  Future<bool> checkBackendHealth(String baseUrl) async {
    try {
      final root = _rootFromApi(baseUrl);
      final res = await _client
          .get(Uri.parse('$root/up'))
          .timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  /// Autentikasi admin ke `/api/login` dan validasi role == 'admin'.
  Future<Map<String, dynamic>> login({
    required String baseUrl,
    required String identifier,
    required String password,
  }) async {
    try {
      final url = Uri.parse('${baseUrl.trim()}/login');
      final response = await _client
          .post(
            url,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'identifier': identifier,
              'email': identifier,
              'nama': identifier,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 6));

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['data'] != null) {
        final user = Map<String, dynamic>.from(data['data']['user'] as Map);
        final role = (user['role'] ?? '').toString().toLowerCase();
        if (role != 'admin') {
          return {
            'success': false,
            'offline': false,
            'message': 'Akun ditemukan, namun bukan memiliki role admin.',
          };
        }
        return {
          'success': true,
          'offline': false,
          'token': data['data']['token']?.toString(),
          'user': user,
          'message': data['message']?.toString() ?? 'Login admin berhasil.',
        };
      }

      return {
        'success': false,
        'offline': false,
        'message': data['message']?.toString() ??
            'Kredensial tidak valid (${response.statusCode}).',
      };
    } catch (_) {
      return {
        'success': false,
        'offline': true,
        'message': 'Server backend tidak terjangkau; mode demo lokal tersedia.',
      };
    }
  }

  /// Logout dari Laravel Sanctum bila token tersedia.
  Future<void> logout({
    required String baseUrl,
    String? token,
  }) async {
    if (token == null || token.isEmpty) return;
    try {
      await _client
          .post(
            Uri.parse('${baseUrl.trim()}/logout'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  void dispose() {
    _client.close();
  }
}
