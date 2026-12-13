import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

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

  static String baseUrl = defaultBaseUrl;

  /// Token sesi pengguna aktif
  static String? token;

  /// Data pengguna yang sedang login
  static Map<String, dynamic>? currentUser;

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
    try {
      final url = Uri.parse('$baseUrl/logout');
      await http.post(url, headers: _headers).timeout(const Duration(seconds: 5));
    } catch (_) {}
    token = null;
    currentUser = null;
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

  // ── MOOD TRACKER ───────────────────────────────────────────────

  /// Ambil daftar catatan mood harian dari backend
  static Future<Map<String, dynamic>> getMoods({
    String? startDate,
    String? endDate,
    String? month,
  }) async {
    try {
      final params = <String, String>{};
      final userId = currentUser?['id'];
      if (userId != null) params['user_id'] = userId.toString();
      if (startDate != null) params['start_date'] = startDate;
      if (endDate != null) params['end_date'] = endDate;
      if (month != null) params['month'] = month;

      final url = Uri.parse('$baseUrl/moods').replace(
        queryParameters: params.isEmpty ? null : params,
      );
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? [],
          'stats': data['stats'],
        };
      }
    } catch (_) {}
    return {'success': false, 'data': []};
  }

  /// Simpan atau perbarui catatan mood pada tanggal tertentu
  static Future<Map<String, dynamic>> saveMood({
    required String date,
    required int score,
    String note = '',
  }) async {
    try {
      final url = Uri.parse('$baseUrl/moods');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'date': date,
              'score': score,
              'note': note,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Hapus catatan mood berdasarkan tanggal (YYYY-MM-DD)
  static Future<bool> deleteMood(String date) async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(
        userId != null ? '$baseUrl/moods/$date?user_id=$userId' : '$baseUrl/moods/$date',
      );
      final response = await http.delete(url, headers: _headers).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── PROFILE ────────────────────────────────────────────────────

  /// Ambil profil pengguna yang sedang login
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final url = Uri.parse('$baseUrl/profile');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data']?['user'] is Map<String, dynamic>) {
          currentUser = Map<String, dynamic>.from(data['data']['user']);
        }
        return {'success': true, 'user': currentUser};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Perbarui profil pengguna (nama, email, nomor telepon)
  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/profile');
      final response = await http
          .put(
            url,
            headers: _headers,
            body: jsonEncode({
              if (name != null) 'name': name,
              if (email != null) 'email': email,
              if (phone != null) 'phone': phone,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        if (data['data']?['user'] is Map<String, dynamic>) {
          currentUser = Map<String, dynamic>.from(data['data']['user']);
        }
        return {'success': true, 'user': currentUser, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal memperbarui profil'};
    } catch (_) {
      return {'success': false, 'message': 'Server tidak terjangkau'};
    }
  }

  /// Ubah kata sandi pengguna
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/profile/password');
      final response = await http
          .put(
            url,
            headers: _headers,
            body: jsonEncode({
              'current_password': currentPassword,
              'new_password': newPassword,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message'] ?? 'Kata sandi diperbarui'};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal mengubah kata sandi'};
    } catch (_) {
      return {'success': false, 'message': 'Server tidak terjangkau'};
    }
  }

  // ── RUANG DISKUSI (FORUM) ──────────────────────────────────────

  /// Ambil daftar postingan ruang diskusi
  static Future<Map<String, dynamic>> getForumPosts() async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(
        userId != null ? '$baseUrl/forum/posts?user_id=$userId' : '$baseUrl/forum/posts',
      );
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data'] ?? []};
      }
    } catch (_) {}
    return {'success': false, 'data': []};
  }

  /// Buat postingan diskusi baru
  static Future<Map<String, dynamic>> createForumPost({
    required String content,
    String? title,
    bool isAnonymous = false,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/forum/posts');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'content': content,
              if (title != null) 'title': title,
              'is_anonymous': isAnonymous,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Toggle like/unlike pada postingan diskusi
  static Future<Map<String, dynamic>> toggleForumLike(String postId) async {
    try {
      final url = Uri.parse('$baseUrl/forum/posts/$postId/like');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Ambil daftar komentar pada suatu postingan
  static Future<Map<String, dynamic>> getForumComments(String postId) async {
    try {
      final url = Uri.parse('$baseUrl/forum/posts/$postId/comments');
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data'] ?? []};
      }
    } catch (_) {}
    return {'success': false, 'data': []};
  }

  /// Kirim komentar pada suatu postingan
  static Future<Map<String, dynamic>> createForumComment({
    required String postId,
    required String content,
    bool isAnonymous = false,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/forum/posts/$postId/comments');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'content': content,
              'is_anonymous': isAnonymous,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'],
          'comment_count': data['comment_count'],
        };
      }
    } catch (_) {}
    return {'success': false};
  }

  // ── ASESMEN DASS-21 ────────────────────────────────────────────

  /// Ambil riwayat hasil asesmen dari backend
  static Future<Map<String, dynamic>> getAssessmentHistory() async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(
        userId != null ? '$baseUrl/assessments?user_id=$userId' : '$baseUrl/assessments',
      );
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data'] ?? []};
      }
    } catch (_) {}
    return {'success': false, 'data': []};
  }

  /// Simpan hasil asesmen DASS-21 ke database
  static Future<Map<String, dynamic>> saveAssessmentResult({
    required int depressionScore,
    required int anxietyScore,
    required int stressScore,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/assessments');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'depression_score': depressionScore,
              'anxiety_score': anxietyScore,
              'stress_score': stressScore,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  // ── CHATBOT ATHENA ─────────────────────────────────────────────

  /// Ambil riwayat sesi chatbot dari backend
  static Future<Map<String, dynamic>> getChatSessions() async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(
        userId != null ? '$baseUrl/chatbot/sessions?user_id=$userId' : '$baseUrl/chatbot/sessions',
      );
      final response = await http.get(url, headers: _headers).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data'] ?? []};
      }
    } catch (_) {}
    return {'success': false, 'data': []};
  }

  /// Kirim pesan ke chatbot Athena dan simpan di database
  static Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    String? sessionId,
    String? botReply,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/chatbot/messages');
      final parsedSessionId = sessionId != null ? int.tryParse(sessionId) : null;
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'message': message,
              if (parsedSessionId != null) 'session_id': parsedSessionId,
              if (botReply != null) 'bot_reply': botReply,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data['data']};
      }
    } catch (_) {}
    return {'success': false};
  }

  /// Hapus sesi percakapan chatbot
  static Future<bool> deleteChatSession(String sessionId) async {
    try {
      final userId = currentUser?['id'];
      final url = Uri.parse(
        userId != null
            ? '$baseUrl/chatbot/sessions/$sessionId?user_id=$userId'
            : '$baseUrl/chatbot/sessions/$sessionId',
      );
      final response = await http.delete(url, headers: _headers).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── POJOK RELAKSASI ────────────────────────────────────────────

  /// Catat aktivitas penggunaan relaksasi ke database
  static Future<bool> logRelaxationUsage({
    int materialId = 1,
    int? durationSeconds,
    String status = 'selesai',
  }) async {
    try {
      final url = Uri.parse('$baseUrl/relaxation/usage');
      final response = await http
          .post(
            url,
            headers: _headers,
            body: jsonEncode({
              'material_id': materialId,
              if (durationSeconds != null) 'duration_seconds': durationSeconds,
              'status': status,
              if (currentUser?['id'] != null) 'user_id': currentUser!['id'],
            }),
          )
          .timeout(const Duration(seconds: 6));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
