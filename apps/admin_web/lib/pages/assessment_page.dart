import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/admin_charts.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Assesmen Mandiri: Kelola instrumen DASS-21, butir pertanyaan, & hasil evaluasi pengguna.
class AssessmentPage extends StatefulWidget {
  final AdminStore store;

  const AssessmentPage({super.key, required this.store});

  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  int _selectedInstrumentId = 1;
  String _severityFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final filteredQuestions = store.questions
        .where((q) => q.assessmentId == _selectedInstrumentId)
        .toList();

    final filteredResults = store.assessmentResults.where((r) {
      if (_severityFilter == 'semua') return true;
      return r.severityLabel.toLowerCase() == _severityFilter;
    }).toList();

    final normalCount =
        store.assessmentResults.where((r) => r.severityLabel == 'Normal').length;
    final mildCount =
        store.assessmentResults.where((r) => r.severityLabel == 'Ringan').length;
    final modCount =
        store.assessmentResults.where((r) => r.severityLabel == 'Sedang').length;
    final severeCount =
        store.assessmentResults.where((r) => r.severityLabel == 'Berat').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn
                ? 'Self Assessment (DASS-21) Management'
                : 'Assesmen Mandiri (DASS-21)',
            subtitle: isEn
                ? 'Manage assessment instruments, stress/anxiety/depression items, and participant results'
                : 'Kelola instrumen asesmen, bank pertanyaan stres/kecemasan/depresi, dan hasil evaluasi pengguna',
            actions: [
              OutlinedButton.icon(
                onPressed: () => _showAddInstrumentDialog(context),
                icon: const Icon(Icons.playlist_add_rounded, size: 18),
                label: Text(isEn ? 'New Instrument' : 'Tambah Instrumen'),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddQuestionDialog(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(isEn ? 'Add Question' : 'Tambah Pertanyaan'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1000
                  ? 4
                  : constraints.maxWidth >= 600
                      ? 2
                      : 1;
              final kpis = [
                KpiStatCard(
                  title: isEn ? 'Active Instruments' : 'Instrumen Aktif',
                  value:
                      '${store.assessments.where((a) => a.isActive).length}/${store.assessments.length}',
                  subtitle: isEn ? 'Awal & Lanjutan' : 'Asesmen awal & lanjutan',
                  icon: Icons.assignment_outlined,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Question Bank' : 'Total Pertanyaan',
                  value: '${store.questions.length}',
                  subtitle: isEn
                      ? 'Stress, Anxiety, Depression'
                      : 'Kategori Stres, Cemas, Depresi',
                  icon: Icons.quiz_outlined,
                  accentColor: AdminColors.info,
                ),
                KpiStatCard(
                  title: isEn ? 'Completed Results' : 'Total Hasil Asesmen',
                  value: '${store.assessmentResults.length}',
                  subtitle: isEn ? 'Recorded evaluations' : 'Rekaman tabel hasil_asesmen',
                  icon: Icons.analytics_outlined,
                  accentColor: AdminColors.success,
                ),
                KpiStatCard(
                  title: isEn ? 'High Priority Cases' : 'Perlu Tindak Lanjut',
                  value: '${modCount + severeCount}',
                  subtitle:
                      '$severeCount Berat • $modCount Sedang',
                  icon: Icons.priority_high_rounded,
                  accentColor: AdminColors.warning,
                ),
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kpis.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 152,
                ),
                itemBuilder: (_, i) => kpis[i],
              );
            },
          ),

          const SizedBox(height: 20),

          // Instruments + Severity Distribution
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 920;
              final instrumentsCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Assessment Instruments' : 'Daftar Instrumen Asesmen',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...store.assessments.map((inst) {
                      final isSelected = inst.id == _selectedInstrumentId;
                      final qCount = store.questions
                          .where((q) => q.assessmentId == inst.id)
                          .length;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: isSelected
                              ? AdminColors.primarySoft
                                  .withValues(alpha: isDark ? 0.14 : 0.7)
                              : AdminColors.surfaceElevated(isDark),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isSelected
                                  ? AdminColors.primary
                                  : AdminColors.border(isDark),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                          onTap: () =>
                              setState(() => _selectedInstrumentId = inst.id),
                          title: Text(
                            inst.judul,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${inst.deskripsi}\nTipe: ${inst.tipe} • $qCount butir pertanyaan',
                            style: TextStyle(
                              fontSize: 12,
                              color: AdminColors.textMuted(isDark),
                            ),
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusBadge.fromStatus(inst.status),
                              const SizedBox(width: 6),
                              Switch(
                                value: inst.isActive,
                                onChanged: (_) =>
                                    store.toggleAssessmentStatus(inst.id),
                              ),
                            ],
                          ),
                        ),
                        ),
                      );
                    }),
                  ],
                ),
              );

              final chartCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Severity Breakdown' : 'Distribusi Tingkat Hasil',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isEn
                          ? 'Distribution across completed evaluations'
                          : 'Sebaran tingkat keparahan dari hasil asesmen pengguna',
                      style: TextStyle(
                        color: AdminColors.textMuted(isDark),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AdminDonutChart(
                      centerValue: '${store.assessmentResults.length}',
                      centerLabel: isEn ? 'Results' : 'Hasil',
                      segments: [
                        DonutSegment(
                          label: 'Normal',
                          value: normalCount.toDouble(),
                          color: AdminColors.success,
                        ),
                        DonutSegment(
                          label: 'Ringan',
                          value: mildCount.toDouble(),
                          color: AdminColors.info,
                        ),
                        DonutSegment(
                          label: 'Sedang',
                          value: modCount.toDouble(),
                          color: AdminColors.warning,
                        ),
                        DonutSegment(
                          label: 'Berat',
                          value: severeCount.toDouble(),
                          color: AdminColors.danger,
                        ),
                      ],
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: instrumentsCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: chartCard),
                  ],
                );
              }
              return Column(
                children: [
                  instrumentsCard,
                  const SizedBox(height: 16),
                  chartCard,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Questions for selected instrument
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn
                      ? 'Questions for Selected Instrument (#$_selectedInstrumentId)'
                      : 'Butir Pertanyaan Instrumen Terpilih (#$_selectedInstrumentId)',
                  subtitle: isEn
                      ? 'Click an instrument above to inspect or manage its questions'
                      : 'Klik salah satu instrumen di atas untuk melihat atau menambah butir pertanyaan',
                ),
                const SizedBox(height: 14),
                if (filteredQuestions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      isEn
                          ? 'No questions added for this instrument yet.'
                          : 'Belum ada pertanyaan pada instrumen ini.',
                      style: TextStyle(color: AdminColors.textMuted(isDark)),
                    ),
                  )
                else
                  ...filteredQuestions.map((q) {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: CircleAvatar(
                        radius: 15,
                        backgroundColor: AdminColors.primarySoft,
                        child: Text(
                          '${q.nomor}',
                          style: const TextStyle(
                            color: AdminColors.primaryDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(q.pertanyaan, style: const TextStyle(fontSize: 13.5)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatusBadge.fromStatus(q.kategori),
                          IconButton(
                            tooltip: 'Hapus pertanyaan',
                            onPressed: () =>
                                store.deleteAssessmentQuestion(q.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AdminColors.danger,
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Participant Results Table
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Participant Assessment Results' : 'Riwayat Hasil Asesmen Pengguna',
                  subtitle: isEn
                      ? 'Stress, Anxiety, Depression scores & clinical guidance notes'
                      : 'Skor stres, kecemasan, depresi, dan interpretasi tindak lanjut',
                  actions: [
                    DropdownButton<String>(
                      value: _severityFilter,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'semua', child: Text('Semua Tingkat')),
                        DropdownMenuItem(value: 'normal', child: Text('Normal')),
                        DropdownMenuItem(value: 'ringan', child: Text('Ringan')),
                        DropdownMenuItem(value: 'sedang', child: Text('Sedang')),
                        DropdownMenuItem(value: 'berat', child: Text('Berat')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _severityFilter = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 860),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        AdminColors.surfaceElevated(isDark),
                      ),
                      columns: const [
                        DataColumn(label: Text('Pengguna')),
                        DataColumn(label: Text('Instrumen')),
                        DataColumn(label: Text('Stres')),
                        DataColumn(label: Text('Cemas')),
                        DataColumn(label: Text('Depresi')),
                        DataColumn(label: Text('Total')),
                        DataColumn(label: Text('Tingkat')),
                        DataColumn(label: Text('Tanggal')),
                      ],
                      rows: filteredResults.map((r) {
                        return DataRow(
                          cells: [
                            DataCell(Text(r.userName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(r.assessmentTitle)),
                            DataCell(Text('${r.skorStres ?? '-'}')),
                            DataCell(Text('${r.skorKecemasan ?? '-'}')),
                            DataCell(Text('${r.skorDepresi ?? '-'}')),
                            DataCell(Text('${r.skorTotal}', style: const TextStyle(fontWeight: FontWeight.w700))),
                            DataCell(StatusBadge.fromStatus(r.severityLabel)),
                            DataCell(Text(formatAdminDateTime(r.tanggal))),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddInstrumentDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String tipe = 'lanjutan';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (c, setDlg) => AlertDialog(
          title: const Text('Tambah Instrumen Asesmen'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Instrumen'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: tipe,
                  decoration: const InputDecoration(labelText: 'Tipe Asesmen'),
                  items: const [
                    DropdownMenuItem(value: 'awal', child: Text('Awal')),
                    DropdownMenuItem(value: 'lanjutan', child: Text('Lanjutan')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => tipe = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                widget.store.addAssessmentInstrument(
                  judul: titleCtrl.text,
                  deskripsi: descCtrl.text,
                  tipe: tipe,
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    ).then((_) {
      titleCtrl.dispose();
      descCtrl.dispose();
    });
  }

  void _showAddQuestionDialog(BuildContext context) {
    final qCtrl = TextEditingController();
    String kategori = 'stres';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (c, setDlg) => AlertDialog(
          title: Text('Tambah Pertanyaan (Instrumen #$_selectedInstrumentId)'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Teks Pertanyaan',
                    hintText: 'Contoh: Saya merasa mudah cemas akhir-akhir ini...',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const [
                    DropdownMenuItem(value: 'stres', child: Text('Stres')),
                    DropdownMenuItem(value: 'kecemasan', child: Text('Kecemasan')),
                    DropdownMenuItem(value: 'depresi', child: Text('Depresi')),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlg(() => kategori = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (qCtrl.text.trim().isEmpty) return;
                widget.store.addAssessmentQuestion(
                  assessmentId: _selectedInstrumentId,
                  pertanyaan: qCtrl.text,
                  kategori: kategori,
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    ).then((_) => qCtrl.dispose());
  }
}
