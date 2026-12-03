import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';

/// Hasil aksi dari Bottom Sheet pencatatan mood harian.
class MoodSheetResult {
  final MoodLevel? level;
  final String note;
  final bool deleted;

  const MoodSheetResult({
    this.level,
    this.note = '',
    this.deleted = false,
  });
}

/// Modal Bottom Sheet untuk mencatat, mengubah, atau menghapus mood harian.
Future<MoodSheetResult?> showMoodEntrySheet({
  required BuildContext context,
  required DateTime date,
  MoodEntryModel? existingEntry,
}) {
  return showModalBottomSheet<MoodSheetResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _MoodEntrySheetContent(
      date: date,
      existingEntry: existingEntry,
    ),
  );
}

class _MoodEntrySheetContent extends StatefulWidget {
  final DateTime date;
  final MoodEntryModel? existingEntry;

  const _MoodEntrySheetContent({
    required this.date,
    this.existingEntry,
  });

  @override
  State<_MoodEntrySheetContent> createState() => _MoodEntrySheetContentState();
}

class _MoodEntrySheetContentState extends State<_MoodEntrySheetContent> {
  late MoodLevel _selectedLevel;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.existingEntry?.level ?? MoodLevel.good;
    _noteController = TextEditingController(
      text: widget.existingEntry?.note ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: MoodColors.surfaceWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.existingEntry == null
                              ? 'Catat Mood Harian'
                              : 'Perbarui Mood Harian',
                          style: MoodTextStyles.cardTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          MoodRepository.formatFullDate(widget.date),
                          style: MoodTextStyles.bodySmall.copyWith(
                            color: MoodColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.existingEntry != null)
                    IconButton(
                      tooltip: 'Hapus catatan mood',
                      onPressed: () => Navigator.of(context).pop(
                        const MoodSheetResult(deleted: true),
                      ),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFE53935),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Bagaimana perasaanmu pada hari ini?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MoodColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: MoodLevel.values.map((level) {
                  final selected = _selectedLevel == level;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLevel = level),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 48,
                              decoration: BoxDecoration(
                                color: level.backgroundColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? level.color
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  level.icon,
                                  color: level.color,
                                  size: selected ? 30 : 25,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 26,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Text(
                                  level.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 9,
                                    height: 1.2,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? MoodColors.navy
                                        : MoodColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteController,
                maxLines: 3,
                minLines: 2,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: MoodColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: 'Tambahkan catatan singkat (opsional)...',
                  hintStyle: MoodTextStyles.bodySmall,
                  filled: true,
                  fillColor: MoodColors.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      MoodSheetResult(
                        level: _selectedLevel,
                        note: _noteController.text,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoodColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan Mood',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
