/// Model data Admin Panel yang selaras dengan skema tabel MySQL `curhatin.sql`.
library;

class AdminUserRecord {
  final int id;
  final String nama;
  final String? email;
  final String? noTelepon;
  final String role; // 'admin' | 'user'
  final String status; // 'aktif' | 'nonaktif'
  final int streak;
  final String devicePlatform; // 'android' | 'ios' | 'web'
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const AdminUserRecord({
    required this.id,
    required this.nama,
    this.email,
    this.noTelepon,
    required this.role,
    required this.status,
    required this.streak,
    required this.devicePlatform,
    required this.createdAt,
    this.lastLoginAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isActive => status == 'aktif';

  AdminUserRecord copyWith({
    String? nama,
    String? email,
    String? noTelepon,
    String? role,
    String? status,
    int? streak,
    String? devicePlatform,
    DateTime? lastLoginAt,
  }) {
    return AdminUserRecord(
      id: id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      noTelepon: noTelepon ?? this.noTelepon,
      role: role ?? this.role,
      status: status ?? this.status,
      streak: streak ?? this.streak,
      devicePlatform: devicePlatform ?? this.devicePlatform,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}

class AuditLogEntry {
  final int id;
  final int? userId;
  final String actorName;
  final String aksi; // CREATE, UPDATE, DELETE, ROLE_CHANGE, MODERATE, LOGIN
  final String namaTabel;
  final String? idRecord;
  final String detail;
  final DateTime waktu;
  final String ipAddress;

  const AuditLogEntry({
    required this.id,
    this.userId,
    required this.actorName,
    required this.aksi,
    required this.namaTabel,
    this.idRecord,
    required this.detail,
    required this.waktu,
    required this.ipAddress,
  });
}

class LoginHistoryEntry {
  final int id;
  final int? userId;
  final String userName;
  final String metodeLogin; // 'google' | 'phone_otp' | 'password'
  final String deviceName;
  final String deviceType; // 'android' | 'ios' | 'web'
  final String osVersion;
  final String? browser;
  final String ipAddress;
  final String lokasi;
  final DateTime waktuLogin;
  final String statusLogin; // 'berhasil' | 'gagal'

  const LoginHistoryEntry({
    required this.id,
    this.userId,
    required this.userName,
    required this.metodeLogin,
    required this.deviceName,
    required this.deviceType,
    required this.osVersion,
    this.browser,
    required this.ipAddress,
    required this.lokasi,
    required this.waktuLogin,
    required this.statusLogin,
  });
}

class AssessmentInstrument {
  final int id;
  final String judul;
  final String deskripsi;
  final String tipe; // 'awal' | 'lanjutan'
  final String status; // 'aktif' | 'nonaktif'
  final DateTime createdAt;

  const AssessmentInstrument({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.tipe,
    required this.status,
    required this.createdAt,
  });

  bool get isActive => status == 'aktif';

  AssessmentInstrument copyWith({
    String? judul,
    String? deskripsi,
    String? tipe,
    String? status,
  }) {
    return AssessmentInstrument(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      tipe: tipe ?? this.tipe,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}

class AssessmentQuestion {
  final int id;
  final int assessmentId;
  final int nomor;
  final String pertanyaan;
  final String kategori; // 'stres' | 'kecemasan' | 'depresi'

  const AssessmentQuestion({
    required this.id,
    required this.assessmentId,
    required this.nomor,
    required this.pertanyaan,
    required this.kategori,
  });

  AssessmentQuestion copyWith({
    int? nomor,
    String? pertanyaan,
    String? kategori,
  }) {
    return AssessmentQuestion(
      id: id,
      assessmentId: assessmentId,
      nomor: nomor ?? this.nomor,
      pertanyaan: pertanyaan ?? this.pertanyaan,
      kategori: kategori ?? this.kategori,
    );
  }
}

class AssessmentResultRecord {
  final int id;
  final int userId;
  final String userName;
  final int assessmentId;
  final String assessmentTitle;
  final DateTime tanggal;
  final int? skorStres;
  final int? skorKecemasan;
  final int? skorDepresi;
  final int skorTotal;
  final String interpretasi;

  const AssessmentResultRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.assessmentId,
    required this.assessmentTitle,
    required this.tanggal,
    this.skorStres,
    this.skorKecemasan,
    this.skorDepresi,
    required this.skorTotal,
    required this.interpretasi,
  });

  String get severityLabel {
    if (skorTotal >= 34) return 'Berat';
    if (skorTotal >= 20) return 'Sedang';
    if (skorTotal >= 10) return 'Ringan';
    return 'Normal';
  }
}

class JournalRecord {
  final int id;
  final int userId;
  final String userName;
  final int? moodScore;
  final String? moodLabel;
  final String jenis; // 'permanen' | 'sementara'
  final String status; // 'aktif' | 'sampah'
  final bool isEncrypted;
  final String metadataSummary;
  final DateTime tanggal;
  final DateTime? expiresAt;
  final DateTime? deletedAt;
  final DateTime? purgeAt;

  const JournalRecord({
    required this.id,
    required this.userId,
    required this.userName,
    this.moodScore,
    this.moodLabel,
    required this.jenis,
    required this.status,
    required this.isEncrypted,
    required this.metadataSummary,
    required this.tanggal,
    this.expiresAt,
    this.deletedAt,
    this.purgeAt,
  });

  bool get isTrash => status == 'sampah';
}

class MoodMasterLevel {
  final int id;
  final String namaMood;
  final String ikon;
  final int nilai;
  final String deskripsi;

  const MoodMasterLevel({
    required this.id,
    required this.namaMood,
    required this.ikon,
    required this.nilai,
    required this.deskripsi,
  });

  MoodMasterLevel copyWith({
    String? namaMood,
    String? deskripsi,
  }) {
    return MoodMasterLevel(
      id: id,
      namaMood: namaMood ?? this.namaMood,
      ikon: ikon,
      nilai: nilai,
      deskripsi: deskripsi ?? this.deskripsi,
    );
  }
}

class MoodLogRecord {
  final int id;
  final int userId;
  final String userName;
  final int moodId;
  final String moodLabel;
  final int moodScore;
  final DateTime tanggal;
  final String sumber; // 'harian' | 'jurnal'
  final bool hasEncryptedNote;

  const MoodLogRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.moodId,
    required this.moodLabel,
    required this.moodScore,
    required this.tanggal,
    required this.sumber,
    required this.hasEncryptedNote,
  });
}

class ForumPostRecord {
  final int id;
  final int userId;
  final String authorName;
  final String judul;
  final String isi;
  final String kategori;
  final bool anonim;
  final String status; // 'aktif' | 'disembunyikan' | 'dihapus'
  final DateTime tanggal;
  final int likeCount;
  final int commentCount;
  final int repostCount;
  final String? flagReason;

  const ForumPostRecord({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.anonim,
    required this.status,
    required this.tanggal,
    required this.likeCount,
    required this.commentCount,
    required this.repostCount,
    this.flagReason,
  });

  ForumPostRecord copyWith({
    String? status,
    String? flagReason,
    int? commentCount,
  }) {
    return ForumPostRecord(
      id: id,
      userId: userId,
      authorName: authorName,
      judul: judul,
      isi: isi,
      kategori: kategori,
      anonim: anonim,
      status: status ?? this.status,
      tanggal: tanggal,
      likeCount: likeCount,
      commentCount: commentCount ?? this.commentCount,
      repostCount: repostCount,
      flagReason: flagReason ?? this.flagReason,
    );
  }
}

class ForumCommentRecord {
  final int id;
  final int postId;
  final int userId;
  final String authorName;
  final String isi;
  final bool anonim;
  final String status; // 'aktif' | 'disembunyikan' | 'dihapus'
  final DateTime tanggal;

  const ForumCommentRecord({
    required this.id,
    required this.postId,
    required this.userId,
    required this.authorName,
    required this.isi,
    required this.anonim,
    required this.status,
    required this.tanggal,
  });

  ForumCommentRecord copyWith({String? status}) {
    return ForumCommentRecord(
      id: id,
      postId: postId,
      userId: userId,
      authorName: authorName,
      isi: isi,
      anonim: anonim,
      status: status ?? this.status,
      tanggal: tanggal,
    );
  }
}

class RelaxationMaterial {
  final int id;
  final String judul;
  final String deskripsi;
  final String jenis; // 'audio' | 'video' | 'timer' | 'cerita' | 'bacaan'
  final String kategori;
  final int durasiMenit;
  final String status; // 'aktif' | 'nonaktif'
  final String mediaRef;
  final int totalPlays;
  final int totalLikes;
  final List<String> timerSteps;

  const RelaxationMaterial({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.jenis,
    required this.kategori,
    required this.durasiMenit,
    required this.status,
    required this.mediaRef,
    required this.totalPlays,
    required this.totalLikes,
    this.timerSteps = const [],
  });

  bool get isActive => status == 'aktif';

  RelaxationMaterial copyWith({
    String? judul,
    String? deskripsi,
    String? jenis,
    String? kategori,
    int? durasiMenit,
    String? status,
    String? mediaRef,
    List<String>? timerSteps,
  }) {
    return RelaxationMaterial(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      jenis: jenis ?? this.jenis,
      kategori: kategori ?? this.kategori,
      durasiMenit: durasiMenit ?? this.durasiMenit,
      status: status ?? this.status,
      mediaRef: mediaRef ?? this.mediaRef,
      totalPlays: totalPlays,
      totalLikes: totalLikes,
      timerSteps: timerSteps ?? this.timerSteps,
    );
  }
}

class DailyActivityItem {
  final int id;
  final String judul;
  final String deskripsi;
  final String jenis; // 'relaksasi' | 'non_relaksasi'
  final String kategori;
  final int durasiMenit;
  final String status; // 'aktif' | 'nonaktif'
  final int completionPercent;

  const DailyActivityItem({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.jenis,
    required this.kategori,
    required this.durasiMenit,
    required this.status,
    required this.completionPercent,
  });

  bool get isActive => status == 'aktif';

  DailyActivityItem copyWith({
    String? status,
    String? judul,
    String? deskripsi,
  }) {
    return DailyActivityItem(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      jenis: jenis,
      kategori: kategori,
      durasiMenit: durasiMenit,
      status: status ?? this.status,
      completionPercent: completionPercent,
    );
  }
}

class AthenaSessionRecord {
  final int id;
  final int userId;
  final String userName;
  final String topicPreview;
  final String status; // 'aktif' | 'selesai' | 'dihapus'
  final int messageCount;
  final int avgResponseMs;
  final bool hasCrisisFlag;
  final DateTime waktuMulai;
  final DateTime waktuTerakhir;

  const AthenaSessionRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.topicPreview,
    required this.status,
    required this.messageCount,
    required this.avgResponseMs,
    required this.hasCrisisFlag,
    required this.waktuMulai,
    required this.waktuTerakhir,
  });

  AthenaSessionRecord copyWith({String? status}) {
    return AthenaSessionRecord(
      id: id,
      userId: userId,
      userName: userName,
      topicPreview: topicPreview,
      status: status ?? this.status,
      messageCount: messageCount,
      avgResponseMs: avgResponseMs,
      hasCrisisFlag: hasCrisisFlag,
      waktuMulai: waktuMulai,
      waktuTerakhir: waktuTerakhir,
    );
  }
}
