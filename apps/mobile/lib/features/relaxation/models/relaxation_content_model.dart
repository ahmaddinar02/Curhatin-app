class MeditationSession {
  final String id;
  final String title;
  final String description;
  final int durationMinutes;
  final List<String> steps;
  final String? ambientSound;

  const MeditationSession({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.steps,
    this.ambientSound,
  });

  factory MeditationSession.fromJson(Map<String, dynamic> json) {
    final timer = json['timer'] is Map<String, dynamic>
        ? json['timer'] as Map<String, dynamic>
        : null;
    final rawSteps = timer?['tahapan'] is List
        ? timer!['tahapan'] as List
        : const [];

    final steps = rawSteps
        .whereType<Map<String, dynamic>>()
        .map((s) => (s['instruksi'] ?? s['nama_tahapan'] ?? '').toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return MeditationSession(
      id: (json['id'] ?? json['id_materi'] ?? '').toString(),
      title: (json['title'] ?? json['judul'] ?? 'Meditasi').toString(),
      description: (json['description'] ?? json['deskripsi'] ?? '').toString(),
      durationMinutes: _asInt(json['durasi_menit'], fallback: 5),
      steps: steps,
      ambientSound: timer?['suara_panduan']?.toString(),
    );
  }
}

class BreathingExercise {
  final String id;
  final String title;
  final String description;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int rounds;

  const BreathingExercise({
    required this.id,
    required this.title,
    required this.description,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.rounds,
  });

  factory BreathingExercise.fromJson(Map<String, dynamic> json) {
    final timer = json['timer'] is Map<String, dynamic>
        ? json['timer'] as Map<String, dynamic>
        : null;

    return BreathingExercise(
      id: (json['id'] ?? json['id_materi'] ?? '').toString(),
      title: (json['title'] ?? json['judul'] ?? 'Latihan Pernapasan').toString(),
      description: (json['description'] ?? json['deskripsi'] ?? '').toString(),
      inhaleSeconds: _asInt(json['inhale_seconds'], fallback: 4),
      holdSeconds: _asInt(json['hold_seconds'], fallback: 4),
      exhaleSeconds: _asInt(json['exhale_seconds'], fallback: 4),
      rounds: _asInt(json['rounds'] ?? timer?['jumlah_pengulangan'], fallback: 6),
    );
  }
}

class RelaxationStory {
  final String id;
  final String title;
  final String author;
  final String excerpt;
  final String content;
  final int readingMinutes;
  final String category;

  const RelaxationStory({
    required this.id,
    required this.title,
    required this.author,
    required this.excerpt,
    required this.content,
    required this.readingMinutes,
    this.category = 'Kesehatan Mental',
  });

  factory RelaxationStory.fromJson(Map<String, dynamic> json) {
    final bacaan = json['bacaan'] is Map<String, dynamic>
        ? json['bacaan'] as Map<String, dynamic>
        : null;

    return RelaxationStory(
      id: (json['id'] ?? json['id_materi'] ?? '').toString(),
      title: (json['title'] ?? json['judul'] ?? '').toString(),
      author: (json['author'] ?? bacaan?['penulis'] ?? 'Tim Curhatin').toString(),
      excerpt: (json['excerpt'] ?? bacaan?['ringkasan'] ?? json['deskripsi'] ?? '').toString(),
      content: (json['content'] ?? bacaan?['konten'] ?? '').toString(),
      readingMinutes: _asInt(
        json['reading_minutes'] ?? bacaan?['estimasi_baca_menit'] ?? json['durasi_menit'],
        fallback: 3,
      ),
      category: (json['category'] ?? json['kategori'] ?? 'Kesehatan Mental').toString(),
    );
  }
}

class RelaxationMusicTrack {
  final String id;
  final String title;
  final String artist;
  final String category;
  final String duration;
  final String? fileAudio;
  final int durationSeconds;
  final bool isLiked;

  const RelaxationMusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.category,
    required this.duration,
    this.fileAudio,
    this.durationSeconds = 0,
    this.isLiked = false,
  });

  factory RelaxationMusicTrack.fromJson(Map<String, dynamic> json) {
    final audio = json['audio'] is Map<String, dynamic>
        ? json['audio'] as Map<String, dynamic>
        : null;
    final seconds = _asInt(json['duration_seconds'] ?? audio?['durasi_detik'], fallback: 180);

    return RelaxationMusicTrack(
      id: (json['id'] ?? json['id_materi'] ?? '').toString(),
      title: (json['title'] ?? json['judul'] ?? '').toString(),
      artist: (json['artist'] ?? audio?['artis'] ?? 'Tim Curhatin').toString(),
      category: (json['category'] ?? audio?['kategori_audio'] ?? json['kategori'] ?? 'Tenang')
          .toString(),
      duration: (json['duration'] ?? _formatClock(seconds)).toString(),
      fileAudio: audio?['file_audio']?.toString(),
      durationSeconds: seconds,
      isLiked: json['is_liked'] == true,
    );
  }
}

class RelaxationAudioStory {
  final String id;
  final String title;
  final String author;
  final String description;
  final String duration;
  final String? fileAudio;
  final int durationSeconds;
  final bool isLiked;

  const RelaxationAudioStory({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.duration,
    this.fileAudio,
    this.durationSeconds = 0,
    this.isLiked = false,
  });

  factory RelaxationAudioStory.fromJson(Map<String, dynamic> json) {
    final audio = json['audio'] is Map<String, dynamic>
        ? json['audio'] as Map<String, dynamic>
        : null;
    final seconds = _asInt(json['duration_seconds'] ?? audio?['durasi_detik'], fallback: 300);

    return RelaxationAudioStory(
      id: (json['id'] ?? json['id_materi'] ?? '').toString(),
      title: (json['title'] ?? json['judul'] ?? '').toString(),
      author: (json['author'] ?? json['artist'] ?? audio?['artis'] ?? 'Tim Curhatin').toString(),
      description: (json['description'] ?? json['deskripsi'] ?? '').toString(),
      duration: (json['duration'] ?? _formatHuman(seconds)).toString(),
      fileAudio: audio?['file_audio']?.toString(),
      durationSeconds: seconds,
      isLiked: json['is_liked'] == true,
    );
  }
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

String _formatClock(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final mins = (safe ~/ 60).toString().padLeft(2, '0');
  final secs = (safe % 60).toString().padLeft(2, '0');
  return '$mins:$secs';
}

String _formatHuman(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final mins = safe ~/ 60;
  final secs = safe % 60;
  return '$mins mnt $secs dtk';
}
