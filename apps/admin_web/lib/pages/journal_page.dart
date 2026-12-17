import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Jurnal Digital: Monitoring statistik & metadata jurnal dengan perlindungan privasi enkripsi.
class JournalPage extends StatefulWidget {
  final AdminStore store;

  const JournalPage({super.key, required this.store});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  String _statusFilter = 'semua';
  String _jenisFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final permCount = store.journals.where((j) => j.jenis == 'permanen').length;
    final tempCount = store.journals.where((j) => j.jenis == 'sementara').length;
    final encryptedCount = store.journals.where((j) => j.isEncrypted).length;

    final filtered = store.journals.where((j) {
      final okStatus = _statusFilter == 'semua' || j.status == _statusFilter;
      final okJenis = _jenisFilter == 'semua' || j.jenis == _jenisFilter;
      return okStatus && okJenis;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Digital Journal Monitoring' : 'Jurnal Digital',
            subtitle: isEn
                ? 'Privacy-preserving oversight of active, temporary, and trashed journals'
                : 'Pemantauan statistik jurnal aktif, sementara, dan kotak sampah dengan privasi enkripsi pengguna',
            actions: [
              ElevatedButton.icon(
                onPressed: () {
                  final purged = store.purgeExpiredTrashJournals();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          purged > 0
                              ? '$purged jurnal sampah kedaluwarsa dibersihkan permanen.'
                              : 'Tidak ada jurnal sampah yang melewati batas retensi.',
                        ),
                        backgroundColor: AdminColors.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
                icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                label: Text(
                  isEn ? 'Purge Expired Trash' : 'Bersihkan Sampah Kedaluwarsa',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Privacy Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AdminColors.infoSoft.withValues(alpha: isDark ? 0.14 : 0.7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AdminColors.info.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, color: AdminColors.info),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isEn
                        ? 'Privacy Protection Active: Journal titles and contents are encrypted (judul_encrypted & isi_jurnal_encrypted). Admin only inspects metadata, retention status, and linked mood tags.'
                        : 'Proteksi Privasi Aktif: Judul dan isi jurnal pengguna tersimpan terenkripsi (judul_encrypted & isi_jurnal_encrypted). Admin hanya melihat metadata, tipe retensi, mood terkait, dan status kotak sampah.',
                    style: TextStyle(
                      color: AdminColors.textPrimary(isDark),
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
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
                  title: isEn ? 'Active Journals' : 'Jurnal Aktif',
                  value: '${store.activeJournalsCount}',
                  subtitle: '$permCount Permanen • $tempCount Sementara',
                  icon: Icons.menu_book_rounded,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Trash Queue' : 'Kotak Sampah',
                  value: '${store.trashJournalsCount}',
                  subtitle:
                      'Retensi ${settings.journalTrashRetentionDays} hari',
                  icon: Icons.delete_sweep_rounded,
                  accentColor: AdminColors.warning,
                ),
                KpiStatCard(
                  title: isEn ? 'Encrypted Records' : 'Terenkripsi',
                  value: '$encryptedCount/${store.journals.length}',
                  subtitle: '100% privasi konten terjaga',
                  icon: Icons.enhanced_encryption_rounded,
                  accentColor: AdminColors.success,
                ),
                KpiStatCard(
                  title: isEn ? 'Mood-Linked Journals' : 'Terhubung Mood',
                  value:
                      '${store.journals.where((j) => j.moodScore != null).length}',
                  subtitle: 'Integrasi otomatis ke Mood Tracker',
                  icon: Icons.link_rounded,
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

          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      isEn ? 'Journal Metadata Ledger' : 'Daftar Metadata Jurnal Digital',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 12,
                      children: [
                        DropdownButton<String>(
                          value: _jenisFilter,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'semua', child: Text('Semua Jenis')),
                            DropdownMenuItem(value: 'permanen', child: Text('Permanen')),
                            DropdownMenuItem(value: 'sementara', child: Text('Sementara')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _jenisFilter = v);
                          },
                        ),
                        DropdownButton<String>(
                          value: _statusFilter,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 'semua', child: Text('Semua Status')),
                            DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                            DropdownMenuItem(value: 'sampah', child: Text('Sampah')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _statusFilter = v);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 880),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        AdminColors.surfaceElevated(isDark),
                      ),
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('Pemilik')),
                        DataColumn(label: Text('Jenis')),
                        DataColumn(label: Text('Mood Terkait')),
                        DataColumn(label: Text('Metadata Privasi')),
                        DataColumn(label: Text('Tanggal')),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: filtered.map((j) {
                        return DataRow(
                          cells: [
                            DataCell(Text('#${j.id}')),
                            DataCell(Text(j.userName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(StatusBadge.fromStatus(j.jenis)),
                            DataCell(
                              j.moodLabel != null
                                  ? StatusBadge(
                                      label: j.moodLabel!,
                                      color: AdminColors.moodColor(j.moodScore ?? 3),
                                    )
                                  : const Text('-'),
                            ),
                            DataCell(Text(j.metadataSummary)),
                            DataCell(Text(formatAdminDate(j.tanggal))),
                            DataCell(StatusBadge.fromStatus(j.status)),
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
}
