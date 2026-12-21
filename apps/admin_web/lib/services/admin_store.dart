import 'package:flutter/material.dart';

import '../core/admin_navigation.dart';
import '../core/admin_settings.dart';
import '../data/mock_admin_data.dart';
import '../models/admin_models.dart';
import 'admin_api_service.dart';

/// Pusat state Admin Web Curhatin yang mengelola autentikasi, navigasi,
/// seluruh data modul, dan pencatatan Audit Log otomatis setiap kali admin beraksi.
class AdminStore extends ChangeNotifier {
  final AdminApiService _apiService;

  AdminStore({AdminApiService? apiService})
      : _apiService = apiService ?? AdminApiService() {
    _loadInitialData();
  }

  bool _isAuthenticated = false;
  bool _isDemoSession = false;
  bool _backendConnected = false;
  bool _isCheckingBackend = false;
  String? _authToken;
  AdminUserRecord? _currentAdmin;
  AdminNavItem _activeNav = AdminNavItem.dashboard;

  late List<AdminUserRecord> _users;
  late List<AuditLogEntry> _auditLogs;
  late List<LoginHistoryEntry> _loginHistory;
  late List<AssessmentInstrument> _assessments;
  late List<AssessmentQuestion> _questions;
  late List<AssessmentResultRecord> _assessmentResults;
  late List<JournalRecord> _journals;
  late List<MoodMasterLevel> _moodMasters;
  late List<MoodLogRecord> _moodLogs;
  late List<ForumPostRecord> _forumPosts;
  late List<ForumCommentRecord> _forumComments;
  late List<RelaxationMaterial> _relaxationMaterials;
  late List<DailyActivityItem> _dailyActivities;
  late List<AthenaSessionRecord> _athenaSessions;

  void _loadInitialData() {
    _users = MockAdminData.initialUsers();
    _auditLogs = MockAdminData.initialAuditLogs();
    _loginHistory = MockAdminData.initialLoginHistory();
    _assessments = MockAdminData.initialAssessments();
    _questions = MockAdminData.initialQuestions();
    _assessmentResults = MockAdminData.initialAssessmentResults();
    _journals = MockAdminData.initialJournals();
    _moodMasters = MockAdminData.initialMoodMasters();
    _moodLogs = MockAdminData.initialMoodLogs();
    _forumPosts = MockAdminData.initialForumPosts();
    _forumComments = MockAdminData.initialForumComments();
    _relaxationMaterials = MockAdminData.initialRelaxationMaterials();
    _dailyActivities = MockAdminData.initialDailyActivities();
    _athenaSessions = MockAdminData.initialAthenaSessions();
  }

  // ── GETTERS ────────────────────────────────────────────────────────
  bool get isAuthenticated => _isAuthenticated;
  bool get isDemoSession => _isDemoSession;
  bool get backendConnected => _backendConnected;
  bool get isCheckingBackend => _isCheckingBackend;
  AdminUserRecord? get currentAdmin => _currentAdmin;
  AdminNavItem get activeNav => _activeNav;

  List<AdminUserRecord> get users => List.unmodifiable(_users);
  List<AuditLogEntry> get auditLogs => List.unmodifiable(_auditLogs);
  List<LoginHistoryEntry> get loginHistory => List.unmodifiable(_loginHistory);
  List<AssessmentInstrument> get assessments => List.unmodifiable(_assessments);
  List<AssessmentQuestion> get questions => List.unmodifiable(_questions);
  List<AssessmentResultRecord> get assessmentResults =>
      List.unmodifiable(_assessmentResults);
  List<JournalRecord> get journals => List.unmodifiable(_journals);
  List<MoodMasterLevel> get moodMasters => List.unmodifiable(_moodMasters);
  List<MoodLogRecord> get moodLogs => List.unmodifiable(_moodLogs);
  List<ForumPostRecord> get forumPosts => List.unmodifiable(_forumPosts);
  List<ForumCommentRecord> get forumComments => List.unmodifiable(_forumComments);
  List<RelaxationMaterial> get relaxationMaterials =>
      List.unmodifiable(_relaxationMaterials);
  List<DailyActivityItem> get dailyActivities =>
      List.unmodifiable(_dailyActivities);
  List<AthenaSessionRecord> get athenaSessions =>
      List.unmodifiable(_athenaSessions);

  // ── RINGKASAN METRIK ───────────────────────────────────────────────
  int get totalUsers => _users.length;
  int get activeUsersCount => _users.where((u) => u.isActive).length;
  int get adminUsersCount => _users.where((u) => u.isAdmin).length;
  int get regularUsersCount => _users.where((u) => !u.isAdmin).length;

  int get activeJournalsCount =>
      _journals.where((j) => j.status == 'aktif').length;
  int get trashJournalsCount =>
      _journals.where((j) => j.status == 'sampah').length;

  double get averageMoodScore {
    if (_moodLogs.isEmpty) return 0;
    final sum = _moodLogs.fold<int>(0, (acc, item) => acc + item.moodScore);
    return sum / _moodLogs.length;
  }

  int get activeForumPostsCount =>
      _forumPosts.where((p) => p.status == 'aktif').length;
  int get hiddenForumPostsCount =>
      _forumPosts.where((p) => p.status == 'disembunyikan').length;

  int get totalRelaxationPlays =>
      _relaxationMaterials.fold<int>(0, (acc, m) => acc + m.totalPlays);

  int get activeAthenaSessionsCount =>
      _athenaSessions.where((s) => s.status == 'aktif').length;
  int get athenaCrisisFlagsCount =>
      _athenaSessions.where((s) => s.hasCrisisFlag).length;

  // ── NAVIGASI & AUTENTIKASI ─────────────────────────────────────────
  void selectNav(AdminNavItem item) {
    if (_activeNav == item) return;
    _activeNav = item;
    notifyListeners();
  }

  Future<bool> checkBackendConnection() async {
    _isCheckingBackend = true;
    notifyListeners();
    final ok = await _apiService.checkBackendHealth(
      AdminSettings.instance.backendBaseUrl,
    );
    _backendConnected = ok;
    _isCheckingBackend = false;
    notifyListeners();
    return ok;
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final trimmedId = identifier.trim();
    if (trimmedId.isEmpty || password.isEmpty) {
      return {
        'success': false,
        'message': 'Email / nama admin dan kata sandi wajib diisi.',
      };
    }

    final apiRes = await _apiService.login(
      baseUrl: AdminSettings.instance.backendBaseUrl,
      identifier: trimmedId,
      password: password,
    );

    if (apiRes['success'] == true) {
      final userMap = apiRes['user'] as Map<String, dynamic>;
      _authToken = apiRes['token']?.toString();
      _backendConnected = true;
      _isDemoSession = false;
      _currentAdmin = _users.firstWhere(
        (u) => u.email?.toLowerCase() == trimmedId.toLowerCase(),
        orElse: () => AdminUserRecord(
          id: int.tryParse(userMap['id']?.toString() ?? '1') ?? 1,
          nama: userMap['name']?.toString() ?? 'Admin Curhatin',
          email: trimmedId.contains('@') ? trimmedId : 'admin@curhatin.test',
          noTelepon: userMap['phone']?.toString(),
          role: 'admin',
          status: 'aktif',
          streak: int.tryParse(userMap['streak']?.toString() ?? '0') ?? 0,
          devicePlatform: 'web',
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ),
      );
      _isAuthenticated = true;
      _activeNav = AdminNavItem.dashboard;
      _recordAudit('LOGIN', 'users', '${_currentAdmin!.id}',
          'Login Admin Web via API Laravel');
      notifyListeners();
      return {'success': true, 'message': apiRes['message']};
    }

    // Fallback demo lokal jika server offline atau kredensial demo admin cocok
    final isDemoCreds = (trimmedId.toLowerCase() == 'admin.demo@curhatin.test' ||
            trimmedId.toLowerCase() == 'admin curhatin' ||
            trimmedId.toLowerCase() == 'rina.moderator@curhatin.test') &&
        password == 'admin123';

    if (apiRes['offline'] == true || isDemoCreds) {
      if (isDemoCreds) {
        loginAsDemo(
          email: trimmedId.toLowerCase().contains('rina')
              ? 'rina.moderator@curhatin.test'
              : 'admin.demo@curhatin.test',
        );
        return {
          'success': true,
          'message': 'Masuk ke Mode Demo Admin Curhatin.',
        };
      }
      return {
        'success': false,
        'message':
            'Backend tidak terjangkau. Gunakan akun demo: admin.demo@curhatin.test / admin123',
      };
    }

    return {
      'success': false,
      'message': apiRes['message'] ?? 'Login gagal.',
    };
  }

  void loginAsDemo({String email = 'admin.demo@curhatin.test'}) {
    _currentAdmin = _users.firstWhere(
      (u) => u.email?.toLowerCase() == email.toLowerCase() && u.isAdmin,
      orElse: () => _users.first,
    );
    _isAuthenticated = true;
    _isDemoSession = true;
    _activeNav = AdminNavItem.dashboard;
    _recordAudit(
      'LOGIN',
      'users',
      '${_currentAdmin!.id}',
      'Sesi Admin Web dimulai (Mode Demo)',
    );
    notifyListeners();
  }

  Future<void> logout() async {
    final actor = _currentAdmin;
    if (actor != null) {
      _recordAudit('LOGOUT', 'users', '${actor.id}', 'Admin keluar dari panel web');
    }
    await _apiService.logout(
      baseUrl: AdminSettings.instance.backendBaseUrl,
      token: _authToken,
    );
    _authToken = null;
    _isAuthenticated = false;
    _isDemoSession = false;
    _currentAdmin = null;
    _activeNav = AdminNavItem.dashboard;
    notifyListeners();
  }

  void updateCurrentAdminProfile({
    required String nama,
    required String email,
    String? phone,
  }) {
    final admin = _currentAdmin;
    if (admin == null) return;
    final updated = admin.copyWith(
      nama: nama.trim(),
      email: email.trim(),
      noTelepon: phone?.trim(),
    );
    _currentAdmin = updated;
    final idx = _users.indexWhere((u) => u.id == admin.id);
    if (idx != -1) {
      _users[idx] = updated;
    }
    _recordAudit('UPDATE', 'users', '${admin.id}', 'Memperbarui profil admin');
    notifyListeners();
  }

  // ── AKSI MODUL PENGGUNA ────────────────────────────────────────────
  void addUser({
    required String nama,
    required String email,
    String? noTelepon,
    required String role,
  }) {
    final nextId =
        (_users.map((e) => e.id).fold<int>(0, (a, b) => a > b ? a : b)) + 1;
    final user = AdminUserRecord(
      id: nextId,
      nama: nama.trim(),
      email: email.trim(),
      noTelepon: noTelepon?.trim(),
      role: role,
      status: 'aktif',
      streak: 0,
      devicePlatform: role == 'admin' ? 'web' : 'android',
      createdAt: DateTime.now(),
      lastLoginAt: null,
    );
    _users.insert(0, user);
    _recordAudit(
      'CREATE',
      'users',
      '$nextId',
      'Menambahkan pengguna ${user.nama} (role: ${user.role})',
    );
    notifyListeners();
  }

  void toggleUserRole(int userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final current = _users[idx];
    final nextRole = current.role == 'admin' ? 'user' : 'admin';
    _users[idx] = current.copyWith(role: nextRole);
    if (_currentAdmin?.id == userId) {
      _currentAdmin = _users[idx];
    }
    _recordAudit(
      'ROLE_CHANGE',
      'users',
      '$userId',
      'Mengubah role ${current.nama} menjadi $nextRole',
    );
    notifyListeners();
  }

  void toggleUserStatus(int userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final current = _users[idx];
    final nextStatus = current.status == 'aktif' ? 'nonaktif' : 'aktif';
    _users[idx] = current.copyWith(status: nextStatus);
    _recordAudit(
      'UPDATE',
      'users',
      '$userId',
      'Mengubah status ${current.nama} menjadi $nextStatus',
    );
    notifyListeners();
  }

  // ── AKSI MODUL ASSESMEN MANDIRI ────────────────────────────────────
  void toggleAssessmentStatus(int assessmentId) {
    final idx = _assessments.indexWhere((a) => a.id == assessmentId);
    if (idx == -1) return;
    final current = _assessments[idx];
    final nextStatus = current.isActive ? 'nonaktif' : 'aktif';
    _assessments[idx] = current.copyWith(status: nextStatus);
    _recordAudit(
      'UPDATE',
      'asesmen',
      '$assessmentId',
      'Mengubah status "${current.judul}" menjadi $nextStatus',
    );
    notifyListeners();
  }

  void addAssessmentInstrument({
    required String judul,
    required String deskripsi,
    required String tipe,
  }) {
    final nextId = (_assessments
            .map((e) => e.id)
            .fold<int>(0, (a, b) => a > b ? a : b)) +
        1;
    _assessments.add(
      AssessmentInstrument(
        id: nextId,
        judul: judul.trim(),
        deskripsi: deskripsi.trim(),
        tipe: tipe,
        status: 'aktif',
        createdAt: DateTime.now(),
      ),
    );
    _recordAudit(
      'CREATE',
      'asesmen',
      '$nextId',
      'Membuat instrumen asesmen "$judul"',
    );
    notifyListeners();
  }

  void addAssessmentQuestion({
    required int assessmentId,
    required String pertanyaan,
    required String kategori,
  }) {
    final nextId =
        (_questions.map((e) => e.id).fold<int>(0, (a, b) => a > b ? a : b)) + 1;
    final nextNumber =
        _questions.where((q) => q.assessmentId == assessmentId).length + 1;
    _questions.add(
      AssessmentQuestion(
        id: nextId,
        assessmentId: assessmentId,
        nomor: nextNumber,
        pertanyaan: pertanyaan.trim(),
        kategori: kategori,
      ),
    );
    _recordAudit(
      'CREATE',
      'pertanyaan_asesmen',
      '$nextId',
      'Menambah pertanyaan #$nextNumber ($kategori) pada asesmen #$assessmentId',
    );
    notifyListeners();
  }

  void deleteAssessmentQuestion(int questionId) {
    final idx = _questions.indexWhere((q) => q.id == questionId);
    if (idx == -1) return;
    final removed = _questions.removeAt(idx);
    _recordAudit(
      'DELETE',
      'pertanyaan_asesmen',
      '$questionId',
      'Menghapus pertanyaan #${removed.nomor} dari asesmen #${removed.assessmentId}',
    );
    notifyListeners();
  }

  // ── AKSI MODUL JURNAL DIGITAL ──────────────────────────────────────
  int purgeExpiredTrashJournals() {
    final now = DateTime.now();
    final before = _journals.length;
    _journals.removeWhere(
      (j) =>
          j.status == 'sampah' &&
          j.purgeAt != null &&
          j.purgeAt!.isBefore(now),
    );
    final purgedCount = before - _journals.length;
    if (purgedCount > 0) {
      _recordAudit(
        'DELETE',
        'jurnal',
        'batch',
        'Membersihkan $purgedCount jurnal sampah kedaluwarsa secara permanen',
      );
      notifyListeners();
    }
    return purgedCount;
  }

  // ── AKSI MODUL MOOD TRACKER ────────────────────────────────────────
  void updateMoodMaster(int moodId, {required String namaMood, required String deskripsi}) {
    final idx = _moodMasters.indexWhere((m) => m.id == moodId);
    if (idx == -1) return;
    _moodMasters[idx] = _moodMasters[idx].copyWith(
      namaMood: namaMood.trim(),
      deskripsi: deskripsi.trim(),
    );
    _recordAudit(
      'UPDATE',
      'mood',
      '$moodId',
      'Memperbarui definisi mood "$namaMood"',
    );
    notifyListeners();
  }

  // ── AKSI MODUL FORUM DISKUSI ───────────────────────────────────────
  void setForumPostStatus(int postId, String nextStatus) {
    final idx = _forumPosts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final current = _forumPosts[idx];
    _forumPosts[idx] = current.copyWith(status: nextStatus);
    _recordAudit(
      'MODERATE',
      'forum_postingan',
      '$postId',
      'Mengubah status postingan "${current.judul}" menjadi $nextStatus',
    );
    notifyListeners();
  }

  void setForumCommentStatus(int commentId, String nextStatus) {
    final idx = _forumComments.indexWhere((c) => c.id == commentId);
    if (idx == -1) return;
    _forumComments[idx] = _forumComments[idx].copyWith(status: nextStatus);
    _recordAudit(
      'MODERATE',
      'forum_komentar',
      '$commentId',
      'Mengubah status komentar #$commentId menjadi $nextStatus',
    );
    notifyListeners();
  }

  // ── AKSI MODUL POJOK RELAKSASI ─────────────────────────────────────
  void toggleRelaxationStatus(int materialId) {
    final idx = _relaxationMaterials.indexWhere((m) => m.id == materialId);
    if (idx == -1) return;
    final current = _relaxationMaterials[idx];
    final nextStatus = current.isActive ? 'nonaktif' : 'aktif';
    _relaxationMaterials[idx] = current.copyWith(status: nextStatus);
    _recordAudit(
      'UPDATE',
      'materi_relaksasi',
      '$materialId',
      'Mengubah status materi "${current.judul}" menjadi $nextStatus',
    );
    notifyListeners();
  }

  void addRelaxationMaterial({
    required String judul,
    required String deskripsi,
    required String jenis,
    required String kategori,
    required int durasiMenit,
    required String mediaRef,
  }) {
    final nextId = (_relaxationMaterials
            .map((e) => e.id)
            .fold<int>(0, (a, b) => a > b ? a : b)) +
        1;
    _relaxationMaterials.insert(
      0,
      RelaxationMaterial(
        id: nextId,
        judul: judul.trim(),
        deskripsi: deskripsi.trim(),
        jenis: jenis,
        kategori: kategori.trim(),
        durasiMenit: durasiMenit,
        status: 'aktif',
        mediaRef: mediaRef.trim(),
        totalPlays: 0,
        totalLikes: 0,
      ),
    );
    _recordAudit(
      'CREATE',
      'materi_relaksasi',
      '$nextId',
      'Menambahkan materi relaksasi "$judul" ($jenis)',
    );
    notifyListeners();
  }

  void toggleDailyActivityStatus(int activityId) {
    final idx = _dailyActivities.indexWhere((a) => a.id == activityId);
    if (idx == -1) return;
    final current = _dailyActivities[idx];
    final nextStatus = current.isActive ? 'nonaktif' : 'aktif';
    _dailyActivities[idx] = current.copyWith(status: nextStatus);
    _recordAudit(
      'UPDATE',
      'aktivitas',
      '$activityId',
      'Mengubah status aktivitas "${current.judul}" menjadi $nextStatus',
    );
    notifyListeners();
  }

  // ── AKSI MODUL ATHENA AI ───────────────────────────────────────────
  void closeAthenaSession(int sessionId) {
    final idx = _athenaSessions.indexWhere((s) => s.id == sessionId);
    if (idx == -1) return;
    _athenaSessions[idx] = _athenaSessions[idx].copyWith(status: 'selesai');
    _recordAudit(
      'UPDATE',
      'chatbot_session',
      '$sessionId',
      'Menutup sesi Athena AI #$sessionId',
    );
    notifyListeners();
  }

  void logAthenaConfigUpdated(String summary) {
    _recordAudit('UPDATE', 'athena_config', 'gemini', summary);
    notifyListeners();
  }

  void _recordAudit(
    String aksi,
    String namaTabel,
    String idRecord,
    String detail,
  ) {
    final nextId =
        (_auditLogs.map((e) => e.id).fold<int>(0, (a, b) => a > b ? a : b)) + 1;
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: nextId,
        userId: _currentAdmin?.id ?? 1,
        actorName: _currentAdmin?.nama ?? 'Admin Curhatin',
        aksi: aksi,
        namaTabel: namaTabel,
        idRecord: idRecord,
        detail: detail,
        waktu: DateTime.now(),
        ipAddress: '127.0.0.1',
      ),
    );
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
