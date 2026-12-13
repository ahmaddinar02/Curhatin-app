import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../services/api_service.dart';
import '../models/mood_entry_model.dart';

/// Penyimpanan lokal in-memory yang tersinkronisasi dengan REST API Laravel
/// untuk catatan mood harian (Dashboard dan MoodTracker tetap sinkron).
class MoodRepository extends ChangeNotifier {
  MoodRepository._internal({
    bool seedDummy = true,
    bool enableRemoteSync = true,
  }) : _enableRemoteSync = enableRemoteSync {
    if (seedDummy) {
      _seedInitialEntries(DateTime.now());
    }
  }

  static final MoodRepository instance = MoodRepository._internal();

  /// Konstruktor terpisah untuk keperluan unit/widget test.
  factory MoodRepository.forTest({DateTime? referenceDate}) {
    final repo = MoodRepository._internal(
      seedDummy: false,
      enableRemoteSync: false,
    );
    if (referenceDate != null) {
      repo._seedInitialEntries(referenceDate);
    }
    return repo;
  }

  final bool _enableRemoteSync;
  final Map<String, MoodEntryModel> _entriesByDate = {};

  MoodEntryModel? getEntry(DateTime date) {
    return _entriesByDate[MoodEntryModel.toDateKey(date)];
  }

  /// Muat ulang data mood user dari backend Laravel.
  Future<void> syncFromBackend({String? startDate, String? endDate}) async {
    if (!_enableRemoteSync) return;

    final res = await ApiService.getMoods(
      startDate: startDate,
      endDate: endDate,
    );
    if (res['success'] != true || res['data'] is! List) return;

    final List list = res['data'];
    if (ApiService.token != null || list.isNotEmpty) {
      _entriesByDate.clear();
      for (final raw in list) {
        if (raw is! Map) continue;
        final dateStr = raw['date']?.toString();
        final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
        if (parsedDate == null) continue;

        final score = int.tryParse(raw['score']?.toString() ?? '') ?? 3;
        final note = raw['note']?.toString() ?? '';
        final updatedAt = DateTime.tryParse(raw['created_at']?.toString() ?? '');

        final normalized = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
        final entry = MoodEntryModel(
          date: normalized,
          level: MoodLevel.fromScore(score),
          note: note.trim(),
          updatedAt: updatedAt ?? DateTime.now(),
        );
        _entriesByDate[entry.dateKey] = entry;
      }
      notifyListeners();
    }
  }

  void saveEntry({
    required DateTime date,
    required MoodLevel level,
    String note = '',
  }) {
    final normalized = DateTime(date.year, date.month, date.day);
    final entry = MoodEntryModel(
      date: normalized,
      level: level,
      note: note.trim(),
      updatedAt: DateTime.now(),
    );
    _entriesByDate[entry.dateKey] = entry;
    notifyListeners();

    if (_enableRemoteSync) {
      unawaited(
        ApiService.saveMood(
          date: entry.dateKey,
          score: entry.level.score,
          note: entry.note,
        ),
      );
    }
  }

  void deleteEntry(DateTime date) {
    final key = MoodEntryModel.toDateKey(date);
    if (_entriesByDate.remove(key) != null) {
      notifyListeners();
      if (_enableRemoteSync) {
        unawaited(ApiService.deleteMood(key));
      }
    }
  }

  /// Mengembalikan 7 tanggal dari Senin hingga Minggu pada minggu yang memuat [anchor].
  List<DateTime> daysInWeek(DateTime anchor) {
    final normalized = DateTime(anchor.year, anchor.month, anchor.day);
    final monday = normalized.subtract(Duration(days: normalized.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  /// Mengembalikan seluruh tanggal pada bulan [monthAnchor] (tanggal 1 s/d akhir bulan).
  List<DateTime> daysInMonth(DateTime monthAnchor) {
    final count = daysCountInMonth(monthAnchor.year, monthAnchor.month);
    return List.generate(
      count,
      (i) => DateTime(monthAnchor.year, monthAnchor.month, i + 1),
    );
  }

  static int daysCountInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  MoodPeriodStats calculateStats(List<DateTime> dates) {
    final entries = <MoodEntryModel>[];
    for (final d in dates) {
      final entry = getEntry(d);
      if (entry != null) entries.add(entry);
    }

    final targetDays = dates.length;
    final loggedDays = entries.length;
    if (loggedDays == 0) {
      return MoodPeriodStats(
        loggedDays: 0,
        targetDays: targetDays,
        consistencyPercent: 0,
        averageScore: 0,
        calmIndexPercent: 0,
        dominantLevel: MoodLevel.neutral,
        peakDayLabel: '-',
        positivePercent: 0,
        neutralPercent: 0,
        anxiousPercent: 0,
      );
    }

    final consistencyPercent =
        ((loggedDays / targetDays) * 100).round().clamp(0, 100);

    var totalScore = 0;
    final counts = <MoodLevel, int>{};
    MoodEntryModel bestEntry = entries.first;

    var positiveCount = 0;
    var neutralCount = 0;

    for (final e in entries) {
      totalScore += e.level.score;
      counts[e.level] = (counts[e.level] ?? 0) + 1;

      if (e.level.score > bestEntry.level.score) {
        bestEntry = e;
      }

      if (e.level == MoodLevel.good || e.level == MoodLevel.veryGood) {
        positiveCount++;
      } else if (e.level == MoodLevel.neutral) {
        neutralCount++;
      }
    }

    final averageScore = totalScore / loggedDays;
    final calmIndexPercent =
        (((positiveCount + neutralCount) / loggedDays) * 100)
            .round()
            .clamp(0, 100);

    MoodLevel dominant = entries.first.level;
    var maxCount = -1;
    for (final pair in counts.entries) {
      if (pair.value > maxCount ||
          (pair.value == maxCount && pair.key.score > dominant.score)) {
        maxCount = pair.value;
        dominant = pair.key;
      }
    }

    final positivePercent = ((positiveCount / loggedDays) * 100).round();
    final neutralPercent =
        ((neutralCount / loggedDays) * 100).round().clamp(0, 100 - positivePercent);
    final anxiousPercent =
        (100 - positivePercent - neutralPercent).clamp(0, 100);

    final peakDayLabel = dates.length <= 7
        ? fullWeekdayName(bestEntry.date.weekday)
        : '${bestEntry.date.day} ${shortMonthName(bestEntry.date.month)}';

    return MoodPeriodStats(
      loggedDays: loggedDays,
      targetDays: targetDays,
      consistencyPercent: consistencyPercent,
      averageScore: averageScore,
      calmIndexPercent: calmIndexPercent,
      dominantLevel: dominant,
      peakDayLabel: peakDayLabel,
      positivePercent: positivePercent,
      neutralPercent: neutralPercent,
      anxiousPercent: anxiousPercent,
    );
  }

  void _seedInitialEntries(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    // Pola dummy 35 hari ke belakang (tidak termasuk hari ini agar user
    // dapat langsung mencoba mencatat mood hari ini secara interaktif).
    const pattern = <MoodLevel>[
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.bad,
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.good,
      MoodLevel.veryBad,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.good,
      MoodLevel.bad,
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.veryGood,
      MoodLevel.bad,
      MoodLevel.good,
      MoodLevel.neutral,
      MoodLevel.good,
      MoodLevel.veryGood,
    ];

    const notes = <String>[
      'Tidur cukup dan pagi terasa ringan.',
      'Berhasil menyelesaikan target kerja hari ini.',
      'Hari berjalan cukup tenang seperti biasa.',
      'Sempat jalan sore sambil mendengarkan musik.',
      'Sedikit kelelahan karena tugas menumpuk.',
      'Mengobrol hangat dengan teman dekat.',
      'Sangat bersyukur dengan progres hari ini!',
    ];

    for (var offset = 1; offset <= 34; offset++) {
      // Sisakan beberapa hari kosong agar konsistensi terlihat realistis.
      if (offset % 6 == 0) continue;
      final date = today.subtract(Duration(days: offset));
      final level = pattern[offset % pattern.length];
      final note = notes[offset % notes.length];
      _entriesByDate[MoodEntryModel.toDateKey(date)] = MoodEntryModel(
        date: date,
        level: level,
        note: note,
        updatedAt: date,
      );
    }
  }

  static String shortWeekdayName(int weekday) {
    const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static String fullWeekdayName(int weekday) {
    const names = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static String shortMonthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[(month - 1).clamp(0, 11)];
  }

  static String fullMonthName(int month) {
    const names = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return names[(month - 1).clamp(0, 11)];
  }

  static String formatFullDate(DateTime date) {
    return '${fullWeekdayName(date.weekday)}, ${date.day} '
        '${fullMonthName(date.month)} ${date.year}';
  }
}
