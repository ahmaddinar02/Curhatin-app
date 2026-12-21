import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../models/admin_models.dart';
import '../services/admin_store.dart';
import '../widgets/admin_charts.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Mood Tracker: Analitik mood agregat, komposisi emosi, & master skala mood 1–5.
class MoodTrackerPage extends StatefulWidget {
  final AdminStore store;

  const MoodTrackerPage({super.key, required this.store});

  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage> {
  String _sourceFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final logs = store.moodLogs;
    final positiveCount = logs.where((l) => l.moodScore >= 4).length;
    final neutralCount = logs.where((l) => l.moodScore == 3).length;
    final lowCount = logs.where((l) => l.moodScore <= 2).length;
    final dailyCount = logs.where((l) => l.sumber == 'harian').length;
    final journalCount = logs.where((l) => l.sumber == 'jurnal').length;

    final filteredLogs = logs.where((l) {
      return _sourceFilter == 'semua' || l.sumber == _sourceFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Mood Tracker Analytics' : 'Mood Tracker',
            subtitle: isEn
                ? 'Aggregate platform mood trends, source breakdown, and mood scale definitions'
                : 'Analitik tren mood harian pengguna, sumber catatan (harian/jurnal), dan master skala mood 1–5',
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
                  title: isEn ? 'Average Mood Score' : 'Rata-Rata Skor Mood',
                  value: store.averageMoodScore.toStringAsFixed(2),
                  subtitle: isEn ? 'Out of 5.00 scale' : 'Dari skala 1.00 – 5.00',
                  icon: Icons.sentiment_satisfied_alt_rounded,
                  accentColor: AdminColors.mood4,
                ),
                KpiStatCard(
                  title: isEn ? 'Total Mood Logs' : 'Total Catatan Mood',
                  value: '${logs.length}',
                  subtitle: '$dailyCount Harian • $journalCount Jurnal',
                  icon: Icons.calendar_month_rounded,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Positive Mood Share' : 'Emosi Positif (4–5)',
                  value: logs.isEmpty
                      ? '0%'
                      : '${((positiveCount / logs.length) * 100).round()}%',
                  subtitle: '$positiveCount catatan Senang / S. Senang',
                  icon: Icons.wb_sunny_outlined,
                  accentColor: AdminColors.mood5,
                ),
                KpiStatCard(
                  title: isEn ? 'Needs Attention (1–2)' : 'Mood Rendah (1–2)',
                  value: '$lowCount',
                  subtitle: isEn ? 'Sad / Very Sad entries' : 'Catatan Sedih / Sangat Sedih',
                  icon: Icons.favorite_border_rounded,
                  accentColor: AdminColors.mood1,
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

          // Charts Row
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final trendCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: isEn ? 'Weekly Average Mood Trend' : 'Tren Rata-Rata Mood Mingguan',
                      subtitle: isEn
                          ? 'Daily platform average mood score (1–5)'
                          : 'Pergerakan rata-rata skor mood seluruh pengguna per hari',
                    ),
                    const SizedBox(height: 16),
                    const AdminLineAreaChart(
                      lineColor: AdminColors.mood4,
                      maxY: 5.0,
                      points: [
                        ChartSeriesPoint('Sen', 3.4),
                        ChartSeriesPoint('Sel', 3.6),
                        ChartSeriesPoint('Rab', 3.2),
                        ChartSeriesPoint('Kam', 3.8),
                        ChartSeriesPoint('Jum', 3.9),
                        ChartSeriesPoint('Sab', 4.1),
                        ChartSeriesPoint('Min', 3.7),
                      ],
                    ),
                  ],
                ),
              );

              final compositionCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: isEn ? 'Emotion Composition' : 'Komposisi Emosi',
                      subtitle: isEn
                          ? 'Positive vs Neutral vs Low moods'
                          : 'Distribusi emosi berdasarkan skala 1–5',
                    ),
                    const SizedBox(height: 20),
                    AdminDonutChart(
                      centerValue: '${logs.length}',
                      centerLabel: isEn ? 'Entries' : 'Entri',
                      segments: [
                        DonutSegment(
                          label: 'Positif (4–5)',
                          value: positiveCount.toDouble(),
                          color: AdminColors.mood5,
                        ),
                        DonutSegment(
                          label: 'Netral (3)',
                          value: neutralCount.toDouble(),
                          color: AdminColors.mood3,
                        ),
                        DonutSegment(
                          label: 'Rendah (1–2)',
                          value: lowCount.toDouble(),
                          color: AdminColors.mood1,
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
                    Expanded(flex: 6, child: trendCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: compositionCard),
                  ],
                );
              }
              return Column(
                children: [
                  trendCard,
                  const SizedBox(height: 16),
                  compositionCard,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Master Mood Scale
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Master Mood Scale (mood table)' : 'Master Skala Mood (Tabel mood)',
                  subtitle: isEn
                      ? 'Configure mood labels and descriptions displayed on mobile check-in'
                      : 'Kelola label & deskripsi 5 level mood yang tampil di halaman beranda pengguna',
                ),
                const SizedBox(height: 14),
                ...store.moodMasters.map((m) {
                  final color = AdminColors.moodColor(m.nilai);
                  final count = logs.where((l) => l.moodId == m.id).length;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.16),
                      child: Text(
                        '${m.nilai}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      m.namaMood,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${m.deskripsi} • $count catatan tercatat',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminColors.textMuted(isDark),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Edit Label Mood',
                      onPressed: () => _showEditMoodDialog(context, m),
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Mood Logs Table
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Recent Mood Records' : 'Log Catatan Mood Terbaru',
                  subtitle: isEn
                      ? 'Daily direct check-ins & journal-linked moods'
                      : 'Catatan mood dari input harian langsung maupun sinkronisasi jurnal',
                  actions: [
                    DropdownButton<String>(
                      value: _sourceFilter,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'semua', child: Text('Semua Sumber')),
                        DropdownMenuItem(value: 'harian', child: Text('Input Harian')),
                        DropdownMenuItem(value: 'jurnal', child: Text('Dari Jurnal')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _sourceFilter = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 780),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        AdminColors.surfaceElevated(isDark),
                      ),
                      columns: const [
                        DataColumn(label: Text('Pengguna')),
                        DataColumn(label: Text('Level Mood')),
                        DataColumn(label: Text('Skor')),
                        DataColumn(label: Text('Sumber')),
                        DataColumn(label: Text('Catatan Terenkripsi')),
                        DataColumn(label: Text('Tanggal')),
                      ],
                      rows: filteredLogs.map((l) {
                        return DataRow(
                          cells: [
                            DataCell(Text(l.userName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(
                              StatusBadge(
                                label: l.moodLabel,
                                color: AdminColors.moodColor(l.moodScore),
                              ),
                            ),
                            DataCell(Text('${l.moodScore}/5')),
                            DataCell(StatusBadge.fromStatus(l.sumber)),
                            DataCell(Text(l.hasEncryptedNote ? 'Ada (Terenkripsi)' : '-')),
                            DataCell(Text(formatAdminDate(l.tanggal))),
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

  void _showEditMoodDialog(BuildContext context, MoodMasterLevel m) {
    final nameCtrl = TextEditingController(text: m.namaMood);
    final descCtrl = TextEditingController(text: m.deskripsi);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Skala Mood #${m.nilai}'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Mood'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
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
              if (nameCtrl.text.trim().isEmpty) return;
              widget.store.updateMoodMaster(
                m.id,
                namaMood: nameCtrl.text,
                deskripsi: descCtrl.text,
              );
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ).then((_) {
      nameCtrl.dispose();
      descCtrl.dispose();
    });
  }
}
