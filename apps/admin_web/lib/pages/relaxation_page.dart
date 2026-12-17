import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/admin_charts.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Pojok Relaksasi: Kurasi materi audio/video/timer/cerita/bacaan & aktivitas harian.
class RelaxationPage extends StatefulWidget {
  final AdminStore store;

  const RelaxationPage({super.key, required this.store});

  @override
  State<RelaxationPage> createState() => _RelaxationPageState();
}

class _RelaxationPageState extends State<RelaxationPage> {
  String _typeFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final totalLikes =
        store.relaxationMaterials.fold<int>(0, (acc, m) => acc + m.totalLikes);
    final activeMaterials =
        store.relaxationMaterials.where((m) => m.isActive).length;

    final filtered = store.relaxationMaterials.where((m) {
      return _typeFilter == 'semua' || m.jenis == _typeFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Relaxation Corner Management' : 'Pojok Relaksasi',
            subtitle: isEn
                ? 'Manage audio, video, breathing timers, stories, readings, and daily activities'
                : 'Kelola konten audio, video, timer pernapasan/grounding, cerita, bacaan & aktivitas harian',
            actions: [
              ElevatedButton.icon(
                onPressed: () => _showAddMaterialDialog(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(isEn ? 'Add Material' : 'Tambah Materi'),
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
                  title: isEn ? 'Curated Materials' : 'Materi Relaksasi',
                  value: '$activeMaterials/${store.relaxationMaterials.length}',
                  subtitle: isEn ? 'Active in mobile app' : 'Status aktif di mobile',
                  icon: Icons.spa_rounded,
                  accentColor: const Color(0xFF14B8A6),
                ),
                KpiStatCard(
                  title: isEn ? 'Total Sessions Played' : 'Total Sesi Diputar',
                  value: '${store.totalRelaxationPlays}',
                  subtitle: 'Dari tabel penggunaan_relaksasi',
                  icon: Icons.play_circle_outline_rounded,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Material Likes' : 'Total Favorit (Like)',
                  value: '$totalLikes',
                  subtitle: 'Dari tabel like_relaksasi',
                  icon: Icons.favorite_border_rounded,
                  accentColor: const Color(0xFFEC4899),
                ),
                KpiStatCard(
                  title: isEn ? 'Daily Activities' : 'Aktivitas Harian',
                  value: '${store.dailyActivities.length}',
                  subtitle:
                      '${store.dailyActivities.where((a) => a.isActive).length} aktif untuk rekomendasi',
                  icon: Icons.checklist_rounded,
                  accentColor: AdminColors.purple,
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

          // Popularity & Daily Activities
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final materialsCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isEn ? 'Relaxation Content Library' : 'Katalog Materi Relaksasi',
                          style: TextStyle(
                            color: AdminColors.heading(isDark),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final t in ['semua', 'audio', 'video', 'timer', 'cerita', 'bacaan'])
                              ChoiceChip(
                                label: Text(
                                  t == 'semua'
                                      ? 'Semua'
                                      : t[0].toUpperCase() + t.substring(1),
                                ),
                                selected: _typeFilter == t,
                                onSelected: (_) => setState(() => _typeFilter = t),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...filtered.map((m) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AdminColors.surfaceElevated(isDark),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AdminColors.border(isDark)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AdminColors.primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconForType(m.jenis),
                                color: AdminColors.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          m.judul,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      StatusBadge.fromStatus(m.status),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    m.deskripsi,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AdminColors.textMuted(isDark),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${m.jenis.toUpperCase()} • ${m.kategori} • ${m.durasiMenit} mnt • ${m.totalPlays} diputar • ${m.totalLikes} suka',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AdminColors.accentBlue(isDark),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (m.timerSteps.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Tahapan Timer: ${m.timerSteps.join(' → ')}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AdminColors.textMuted(isDark),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: m.isActive,
                              onChanged: (_) =>
                                  store.toggleRelaxationStatus(m.id),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );

              final activitiesCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Daily Activity Recommendations' : 'Aktivitas Harian (Tabel aktivitas)',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isEn
                          ? 'Toggle recommendations & inspect completion rates'
                          : 'Aktif/nonaktifkan rekomendasi aktivitas & pantau tingkat penyelesaian',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminColors.textMuted(isDark),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...store.dailyActivities.map((a) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AdminColors.surfaceElevated(isDark),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AdminColors.border(isDark)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${a.judul} (${a.durasiMenit} mnt)',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: a.isActive,
                                  onChanged: (_) =>
                                      store.toggleDailyActivityStatus(a.id),
                                ),
                              ],
                            ),
                            Text(
                              a.deskripsi,
                              style: TextStyle(
                                fontSize: 12,
                                color: AdminColors.textMuted(isDark),
                              ),
                            ),
                            const SizedBox(height: 8),
                            AdminProgressRow(
                              label: 'Tingkat Penyelesaian',
                              count: a.completionPercent,
                              total: 100,
                              color: a.jenis == 'relaksasi'
                                  ? const Color(0xFF14B8A6)
                                  : AdminColors.primary,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: materialsCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: activitiesCard),
                  ],
                );
              }
              return Column(
                children: [
                  materialsCard,
                  const SizedBox(height: 16),
                  activitiesCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'audio':
        return Icons.music_note_rounded;
      case 'video':
        return Icons.ondemand_video_rounded;
      case 'timer':
        return Icons.timer_outlined;
      case 'cerita':
        return Icons.auto_stories_outlined;
      case 'bacaan':
      default:
        return Icons.menu_book_outlined;
    }
  }

  void _showAddMaterialDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Tenang');
    final durCtrl = TextEditingController(text: '5');
    final refCtrl = TextEditingController(text: 'demo/audio/baru.mp3');
    String jenis = 'audio';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (c, setDlg) => AlertDialog(
          title: const Text('Tambah Materi Relaksasi'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul Materi'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: jenis,
                    decoration: const InputDecoration(labelText: 'Jenis Konten'),
                    items: const [
                      DropdownMenuItem(value: 'audio', child: Text('Audio')),
                      DropdownMenuItem(value: 'video', child: Text('Video')),
                      DropdownMenuItem(value: 'timer', child: Text('Timer')),
                      DropdownMenuItem(value: 'cerita', child: Text('Ruang Cerita')),
                      DropdownMenuItem(value: 'bacaan', child: Text('Ruang Pustaka')),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => jenis = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: durCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Durasi (Menit)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: refCtrl,
                    decoration: const InputDecoration(labelText: 'Path / Referensi Media'),
                  ),
                ],
              ),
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
                widget.store.addRelaxationMaterial(
                  judul: titleCtrl.text,
                  deskripsi: descCtrl.text,
                  jenis: jenis,
                  kategori: catCtrl.text,
                  durasiMenit: int.tryParse(durCtrl.text) ?? 5,
                  mediaRef: refCtrl.text,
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
      catCtrl.dispose();
      durCtrl.dispose();
      refCtrl.dispose();
    });
  }
}
