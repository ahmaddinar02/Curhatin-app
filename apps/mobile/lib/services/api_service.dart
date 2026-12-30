import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import 'music_player_service.dart';

class ApiService {
  /// Base URL API Laravel
  /// - Android Emulator: 10.0.2.2:8000
  /// - Windows / Web / iOS Simulator: 127.0.0.1:8000
  /// - HP Fisik: Ganti dengan IP laptop Anda (contoh: http://192.168.1.10:8000/api)
  static String get defaultBaseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api';
      }
    } catch (_) {}
    return 'http://127.0.0.1:8000/api';
  }

  // Gunakan defaultBaseUrl untuk backend lokal (ganti ke URL tunnel jika sedang memakai Cloudflare Tunnel)
  static String baseUrl = defaultBaseUrl;

  /// Token sesi pengguna aktif
  static String? token;

  /// Optional HTTP client khusus unit/widget test
  static http.Client? testClient;

  /// Data pengguna yang sedang login
  static Map<String, dynamic>? currentUser;

  /// Role akun yang sedang aktif (default 'user' saat belum login di mode demo)
  static String get currentUserRole =>
      (currentUser?['role'] ?? 'user').toString().toLowerCase();

  /// Validasi apakah akun aktif memiliki role 'user'
  static bool get isUserRole => currentUserRole == 'user';

  /// Nama tampilan akun yang sedang aktif
  static String get currentUserName {
    final raw = (currentUser?['nama'] ?? currentUser?['name'] ?? '')
        .toString()
        .trim();
    return raw.isEmpty ? 'Naufal Ahmad' : raw;
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ── AUTHENTICATION ─────────────────────────────────────────────

  /// Registrasi akun baru
  static Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/register');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'nama': name,
              'no_telepon': phone,
              'password': password,
              'password_confirmation': confirmPassword,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data['data'] != null) {
          token = data['data']['token'];
          currentUser = data['data']['user'];
        }
        return {'success': true, 'message': data['message'] ?? 'Pendaftaran berhasil'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registrasi gagal (${response.statusCode})',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server backend: $e',
      };
    }
  }

  /// Login akun (bisa nomor telepon atau nama lengkap)
  static Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/login');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'identifier': phone,
              'no_telepon': phone,
              'nama': phone,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['data'] != null) {
          token = data['data']['token'];
          currentUser = data['data']['user'];
        }
        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'user': currentUser,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Nama/Nomor telepon atau password salah',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke backend: $e. Pastikan server backend aktif.',
      };
    }
  }

  /// Logout akun dari sesi aplikasi dan server
  static Future<void> logout() async {
    unawaited(MusicPlayerService.instance.stop());
    try {
      final url = Uri.parse('$baseUrl/logout');
      await http.post(url, headers: _headers).timeout(const Duration(seconds: 5));
    } catch (_) {}
    token = null;
    currentUser = null;
  }

  // ── PROFIL PENGGUNA ────────────────────────────────────────────

  /// Ambil data profil terbaru akun yang sedang login dari database
  static Future<Map<String, dynamic>> getProfile() =>
      _profileRequest((client, url) => client.get(url, headers: _headers));

  /// Simpan perubahan profil akun yang sedang login ke database
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) =>
      _profileRequest(
        (client, url) => client.put(
          url,
          headers: _headers,
          body: jsonEncode({
            'nama': name,
            'email': email,
            'no_telepon': phone,
          }),
        ),
      );

  static Future<Map<String, dynamic>> _profileRequest(
    Future<http.Response> Function(http.Client client, Uri url) send,
  ) async {
    final requestToken = token;
    final client = testClient ?? http.Client();
    try {
      final response = await send(client, Uri.parse('$baseUrl/profile'))
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Abaikan respons lama bila akun sudah logout atau berganti
        if (token == requestToken) currentUser = data['data']['user'];
        return {'success': true};
      }
      return {
        'success': false,
        'unauthorized': response.statusCode == 401,
        'message': data['message'],
      };
    } catch (_) {
      return {'success': false};
    } finally {
      if (testClient == null) client.close();
    }
  }

  // ── JURNAL DIGITAL ─────────────────────────────────────────────

  /// Ambil daftar jurnal aktif
  static Future<Map<String, dynamic>> getJournals() async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(userId != null ? '$baseUrl/journals?user_id=$userId' : '$baseUrl/journals');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? [],
          'trash_count': data['trash_count'] ?? 0,
        };
      }
    } catch (e) {
      // Backend offline
    }
    return {'success': false, 'data': []};
  }

  /// Ambil daftar kotak sampah jurnal
  static Future<List<dynamic>> getTrashJournals() async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(userId != null ? '$baseUrl/journals/trash?user_id=$userId' : '$baseUrl/journals/trash');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? [];
      }
    } catch (_) {}
    return [];
  }

  /// Simpan jurnal baru
  static Future<Map<String, dynamic>> createJournal({
    required String title,
    required String content,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/journals');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'title': title,
              'content': content,
              'user_id': currentUser?['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Perbarui catatan jurnal yang sudah ada
  static Future<Map<String, dynamic>> updateJournal({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/journals/$id');
      final response = await http
          .put(
            url,
            headers: _headers,
            body: jsonEncode({
              'title': title,
              'content': content,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Pindahkan jurnal ke kotak sampah
  static Future<bool> deleteJournal(String id) async {
    try {
      final url = Uri.parse('$baseUrl/journals/$id');
      final response = await http.delete(url, headers: _headers).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Pulihkan jurnal dari kotak sampah
  static Future<bool> restoreJournal(String id) async {
    try {
      final url = Uri.parse('$baseUrl/journals/$id/restore');
      final response = await http.post(url, headers: _headers).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Hapus permanen jurnal
  static Future<bool> permanentDeleteJournal(String id) async {
    try {
      final url = Uri.parse('$baseUrl/journals/$id/permanent');
      final response = await http.delete(url, headers: _headers).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── FORUM DISKUSI (ROLE USER) ───────────────────────────────────

  /// Ambil daftar postingan forum aktif dari backend
  static Future<Map<String, dynamic>> getForumPosts() async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/forum/posts?user_id=$userId'
            : '$baseUrl/forum/posts',
      );
      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'current_user': data['current_user'],
          'data': data['data'] ?? [],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur forum diskusi hanya tersedia untuk akun role user.',
          'data': [],
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false, 'data': []};
  }

  /// Buat postingan forum baru sebagai user aktif
  static Future<Map<String, dynamic>> createForumPost({
    required String content,
    String? title,
    bool anonymous = false,
  }) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse('$baseUrl/forum/posts');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'isi': content,
              if (title != null && title.trim().isNotEmpty) 'judul': title.trim(),
              'anonim': anonymous,
              'user_id': ?userId,
            }),
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'data': data['data'],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur forum diskusi hanya tersedia untuk akun role user.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  /// Toggle like pada postingan forum
  static Future<Map<String, dynamic>> toggleForumLike(String postId) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse('$baseUrl/forum/posts/$postId/like');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'user_id': ?userId,
            }),
          )
          .timeout(const Duration(seconds: 6));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'data': data['data'],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur forum diskusi hanya tersedia untuk akun role user.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  /// Ambil daftar komentar aktif untuk postingan tertentu
  static Future<Map<String, dynamic>> getForumComments(String postId) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/forum/posts/$postId/comments?user_id=$userId'
            : '$baseUrl/forum/posts/$postId/comments',
      );
      final response = await http
          .get(url, headers: _headers)
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'data': data['data'] ?? [],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur forum diskusi hanya tersedia untuk akun role user.',
          'data': [],
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false, 'data': []};
  }

  /// Kirim komentar baru pada postingan forum
  static Future<Map<String, dynamic>> createForumComment({
    required String postId,
    required String content,
    bool anonymous = false,
  }) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse('$baseUrl/forum/posts/$postId/comments');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'isi': content,
              'anonim': anonymous,
              'user_id': ?userId,
            }),
          )
          .timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'data': data['data'],
          'comment_count': data['comment_count'],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur forum diskusi hanya tersedia untuk akun role user.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  // ── AI CHATBOT ATHENA ─────────────────────────────────────────

  static Future<http.Response> _httpGet(Uri url) {
    if (testClient != null) {
      return testClient!.get(url, headers: _headers);
    }
    return http.get(url, headers: _headers);
  }

  static Future<http.Response> _httpPost(Uri url, {Object? body}) {
    if (testClient != null) {
      return testClient!.post(url, headers: _headers, body: body);
    }
    return http.post(url, headers: _headers, body: body);
  }

  static Future<http.Response> _httpDelete(Uri url) {
    if (testClient != null) {
      return testClient!.delete(url, headers: _headers);
    }
    return http.delete(url, headers: _headers);
  }

  static Future<http.Response> _httpPatch(Uri url, {Object? body}) {
    if (testClient != null) {
      return testClient!.patch(url, headers: _headers, body: body);
    }
    return http.patch(url, headers: _headers, body: body);
  }

  /// Ambil maksimal 10 riwayat sesi chat terakhir milik user aktif
  static Future<Map<String, dynamic>> getChatSessions({int limit = 10}) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/chatbot/sessions?limit=$limit&user_id=$userId'
            : '$baseUrl/chatbot/sessions?limit=$limit',
      );
      final response =
          await _httpGet(url).timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'data': data['data'] ?? [],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur chatbot hanya tersedia untuk akun role user.',
          'data': [],
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false, 'data': []};
  }

  /// Ambil daftar pesan dalam satu sesi chatbot
  static Future<Map<String, dynamic>> getChatMessages(String sessionId) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/chatbot/sessions/$sessionId/messages?user_id=$userId'
            : '$baseUrl/chatbot/sessions/$sessionId/messages',
      );
      final response =
          await _httpGet(url).timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'session': data['session'],
          'data': data['data'] ?? [],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur chatbot hanya tersedia untuk akun role user.',
          'data': [],
        };
      }
      return {
        'success': false,
        'forbidden': false,
        'message': data['message'] ?? 'Gagal memuat riwayat pesan.',
        'data': [],
      };
    } catch (_) {}
    return {'success': false, 'forbidden': false, 'data': []};
  }

  /// Kirim pesan ke Athena AI via backend Laravel & Gemini API
  static Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    String? sessionId,
  }) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final parsedSessionId =
          sessionId != null ? int.tryParse(sessionId) : null;
      final url = Uri.parse('$baseUrl/chatbot/messages');
      final response = await _httpPost(
        url,
        body: jsonEncode({
          'message': message,
          'session_id': ?parsedSessionId,
          'user_id': ?userId,
        }),
      ).timeout(const Duration(seconds: 30));
      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'session': data['session'],
          'user_message': data['user_message'],
          'bot_message': data['bot_message'],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur chatbot hanya tersedia untuk akun role user.',
        };
      }
      return {
        'success': false,
        'forbidden': false,
        'backend_error': true,
        'message': data['message'] ??
            'Maaf, Athena mengalami kendala (${response.statusCode}).',
        'detail': data['detail'],
      };
    } catch (_) {}
    return {'success': false, 'forbidden': false, 'offline': true};
  }

  /// Soft delete sesi chatbot di backend
  static Future<Map<String, dynamic>> deleteChatSession(String sessionId) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/chatbot/sessions/$sessionId?user_id=$userId'
            : '$baseUrl/chatbot/sessions/$sessionId',
      );
      final response =
          await _httpDelete(url).timeout(const Duration(seconds: 8));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'forbidden': false,
          'message': data['message'],
        };
      }
      if (response.statusCode == 403) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur chatbot hanya tersedia untuk akun role user.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  // ── POJOK RELAKSASI ───────────────────────────────────────────

  static Uri _buildRelaxationUri(String path, [Map<String, String>? query]) {
    final userId = currentUser?['id'] ?? currentUser?['id_user'];
    final params = <String, String>{
      if (query != null) ...query,
      if (userId != null) 'user_id': '$userId',
    };
    final base = Uri.parse('$baseUrl$path');
    return params.isEmpty ? base : base.replace(queryParameters: params);
  }

  static Future<Map<String, dynamic>> _getRelaxationJson(
    String path, {
    Map<String, String>? query,
  }) async {
    try {
      final url = _buildRelaxationUri(path, query);
      final response = await _httpGet(url).timeout(const Duration(seconds: 6));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data is Map<String, dynamic>) {
        return {'success': true, 'forbidden': false, ...data};
      }
      if (response.statusCode == 403 && data is Map<String, dynamic>) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ??
              'Akses ditolak. Fitur Pojok Relaksasi hanya tersedia untuk akun role user.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  /// Ringkasan 5 fitur Pojok Relaksasi dan statistik penggunaan user aktif.
  static Future<Map<String, dynamic>> getRelaxationOverview() =>
      _getRelaxationJson('/relaxation/overview');

  /// 1. Ambil daftar materi & pengaturan fitur Meditasi.
  static Future<Map<String, dynamic>> getRelaxationMeditation() =>
      _getRelaxationJson('/relaxation/meditation');

  /// 2. Ambil daftar latihan fitur Pernapasan beserta streak user.
  static Future<Map<String, dynamic>> getRelaxationBreathing() =>
      _getRelaxationJson('/relaxation/breathing');

  /// 3. Ambil daftar lagu Musik Relaksasi (opsional filter kategori).
  static Future<Map<String, dynamic>> getRelaxationMusic({String? kategori}) =>
      _getRelaxationJson(
        '/relaxation/music',
        query: kategori != null && kategori != 'Semua'
            ? {'kategori': kategori}
            : null,
      );

  /// 4. Ambil daftar artikel Ruang Pustaka (opsional filter kategori).
  static Future<Map<String, dynamic>> getRelaxationLibrary({String? kategori}) =>
      _getRelaxationJson(
        '/relaxation/library',
        query: kategori != null && kategori != 'Semua'
            ? {'kategori': kategori}
            : null,
      );

  /// 5. Ambil daftar audio Ruang Cerita.
  static Future<Map<String, dynamic>> getRelaxationStories() =>
      _getRelaxationJson('/relaxation/stories');

  /// Toggle like/favorit pada materi relaksasi.
  static Future<Map<String, dynamic>> toggleRelaxationLike(String materiId) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = _buildRelaxationUri('/relaxation/materials/$materiId/like');
      final response = await _httpPost(
        url,
        body: jsonEncode({'user_id': ?userId}),
      ).timeout(const Duration(seconds: 6));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data is Map<String, dynamic>) {
        return {'success': true, 'forbidden': false, 'data': data['data']};
      }
      if (response.statusCode == 403 && data is Map<String, dynamic>) {
        return {
          'success': false,
          'forbidden': true,
          'message': data['message'] ?? 'Akses ditolak.',
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  /// Catat mulai atau selesai sesi relaksasi ke tabel penggunaan_relaksasi.
  static Future<Map<String, dynamic>> startRelaxationSession({
    int? materiId,
    required String fitur,
    int durationSeconds = 0,
    String status = 'berlangsung',
  }) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = _buildRelaxationUri('/relaxation/sessions');
      final response = await _httpPost(
        url,
        body: jsonEncode({
          'id_materi': ?materiId,
          'fitur': fitur,
          'durasi_penggunaan': durationSeconds,
          'status': status,
          'user_id': ?userId,
        }),
      ).timeout(const Duration(seconds: 6));
      final data = jsonDecode(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data is Map<String, dynamic>) {
        return {
          'success': true,
          'forbidden': false,
          'streak': data['streak'],
          'data': data['data'],
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }

  /// Perbarui sesi relaksasi yang sedang berlangsung (selesai / dibatalkan).
  static Future<Map<String, dynamic>> updateRelaxationSession(
    String sessionId, {
    int? durationSeconds,
    String? status,
  }) async {
    try {
      final userId = currentUser?['id'] ?? currentUser?['id_user'];
      final url = _buildRelaxationUri('/relaxation/sessions/$sessionId');
      final response = await _httpPatch(
        url,
        body: jsonEncode({
          'durasi_penggunaan': ?durationSeconds,
          'status': ?status,
          'user_id': ?userId,
        }),
      ).timeout(const Duration(seconds: 6));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data is Map<String, dynamic>) {
        return {
          'success': true,
          'forbidden': false,
          'streak': data['streak'],
          'data': data['data'],
        };
      }
    } catch (_) {}
    return {'success': false, 'forbidden': false};
  }
}
