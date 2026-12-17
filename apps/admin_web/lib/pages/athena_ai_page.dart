import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/admin_charts.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Athena AI: Monitoring sesi chatbot terenkripsi, parameter model Gemini, & safety guardrails.
class AthenaAiPage extends StatefulWidget {
  final AdminStore store;

  const AthenaAiPage({super.key, required this.store});

  @override
  State<AthenaAiPage> createState() => _AthenaAiPageState();
}

class _AthenaAiPageState extends State<AthenaAiPage> {
  late TextEditingController _promptCtrl;
  late String _selectedModel;
  late double _temperature;
  late int _maxTokens;
  late bool _crisisGuard;

  @override
  void initState() {
    super.initState();
    final settings = AdminSettings.instance;
    _promptCtrl = TextEditingController(text: settings.athenaSystemPrompt);
    _selectedModel = settings.athenaModel;
    _temperature = settings.athenaTemperature;
    _maxTokens = settings.athenaMaxOutputTokens;
    _crisisGuard = settings.athenaCrisisGuardEnabled;
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final totalMsgs =
        store.athenaSessions.fold<int>(0, (acc, s) => acc + s.messageCount);
    final avgMs = store.athenaSessions.isEmpty
        ? 0
        : (store.athenaSessions.fold<int>(0, (a, s) => a + s.avgResponseMs) /
                store.athenaSessions.length)
            .round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Athena AI Chatbot Monitor' : 'Athena AI — Monitor & Guardrails',
            subtitle: isEn
                ? 'Configure Gemini model parameters, crisis escalation rules, and encrypted session metrics'
                : 'Konfigurasi model GeminiService, pagar keselamatan krisis, dan metrik sesi chatbot terenkripsi',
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
                  title: isEn ? 'Chat Sessions' : 'Total Sesi Athena',
                  value: '${store.athenaSessions.length}',
                  subtitle: '${store.activeAthenaSessionsCount} aktif saat ini',
                  icon: Icons.auto_awesome_rounded,
                  accentColor: AdminColors.purple,
                ),
                KpiStatCard(
                  title: isEn ? 'Messages Processed' : 'Total Pesan Terkirim',
                  value: '$totalMsgs',
                  subtitle: 'Dari tabel chatbot_message',
                  icon: Icons.chat_outlined,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Avg Response Latency' : 'Rata-Rata Latensi AI',
                  value: '$avgMs ms',
                  subtitle: 'Model: ${settings.athenaModel}',
                  icon: Icons.speed_rounded,
                  accentColor: AdminColors.info,
                ),
                KpiStatCard(
                  title: isEn ? 'Crisis Guardrail Triggers' : 'Deteksi Guardrail Krisis',
                  value: '${store.athenaCrisisFlagsCount}',
                  subtitle: 'Eskalasi hotline 119 / Sejiwa',
                  icon: Icons.health_and_safety_rounded,
                  accentColor: store.athenaCrisisFlagsCount > 0
                      ? AdminColors.warning
                      : AdminColors.success,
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

          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 920;

              final configCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/chatbot_logo.png',
                          height: 36,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.smart_toy_rounded,
                            color: AdminColors.purple,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn
                                    ? 'Gemini AI Engine Parameters'
                                    : 'Parameter Mesin AI Athena (Gemini)',
                                style: TextStyle(
                                  color: AdminColors.heading(isDark),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Diselaraskan dengan backend/app/Services/GeminiService.php',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AdminColors.textMuted(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedModel,
                      decoration: const InputDecoration(labelText: 'Model Gemini'),
                      items: const [
                        DropdownMenuItem(
                          value: 'gemini-3.5-flash-lite',
                          child: Text('gemini-3.5-flash-lite (Default)'),
                        ),
                        DropdownMenuItem(
                          value: 'gemini-2.5-flash',
                          child: Text('gemini-2.5-flash'),
                        ),
                        DropdownMenuItem(
                          value: 'gemini-2.5-pro',
                          child: Text('gemini-2.5-pro'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedModel = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Temperature: ${_temperature.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text('Max Tokens: $_maxTokens',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Slider(
                      value: _temperature,
                      min: 0.1,
                      max: 1.2,
                      divisions: 11,
                      onChanged: (v) => setState(() => _temperature = v),
                    ),
                    Slider(
                      value: _maxTokens.toDouble(),
                      min: 200,
                      max: 1500,
                      divisions: 13,
                      onChanged: (v) => setState(() => _maxTokens = v.round()),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Pagar Keselamatan Krisis (Hotline 119 / Sejiwa)',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        'Larang diagnosis klinis & tampilkan rujukan darurat Kemenkes RI otomatis',
                        style: TextStyle(
                          fontSize: 12,
                          color: AdminColors.textMuted(isDark),
                        ),
                      ),
                      value: _crisisGuard,
                      onChanged: (v) => setState(() => _crisisGuard = v),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _promptCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'System Instruction Athena AI',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          settings.updateAthenaConfig(
                            model: _selectedModel,
                            temperature: _temperature,
                            maxOutputTokens: _maxTokens,
                            crisisGuardEnabled: _crisisGuard,
                            systemPrompt: _promptCtrl.text,
                          );
                          store.logAthenaConfigUpdated(
                            'Memperbarui konfigurasi Athena ($_selectedModel, temp ${_temperature.toStringAsFixed(2)})',
                          );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text('Konfigurasi Athena AI disimpan.'),
                                backgroundColor: AdminColors.purple,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                        },
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Simpan Konfigurasi Athena'),
                      ),
                    ),
                  ],
                ),
              );

              final volumeCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: isEn ? 'Daily Chat Volume' : 'Volume Percakapan Harian',
                      subtitle: isEn
                          ? 'Messages handled by Athena AI over 7 days'
                          : 'Jumlah pesan yang ditangani Athena selama 7 hari terakhir',
                    ),
                    const SizedBox(height: 18),
                    const AdminLineAreaChart(
                      lineColor: AdminColors.purple,
                      points: [
                        ChartSeriesPoint('Sen', 18),
                        ChartSeriesPoint('Sel', 26),
                        ChartSeriesPoint('Rab', 22),
                        ChartSeriesPoint('Kam', 34),
                        ChartSeriesPoint('Jum', 29),
                        ChartSeriesPoint('Sab', 41),
                        ChartSeriesPoint('Min', 39),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AdminColors.purpleSoft.withValues(alpha: isDark ? 0.16 : 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline_rounded, color: AdminColors.purple),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pesan percakapan terenkripsi (pesan_encrypted). Admin memantau metadata sesi & sinyal keselamatan krisis tanpa membaca isi curhat pribadi.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AdminColors.textPrimary(isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: configCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: volumeCard),
                  ],
                );
              }
              return Column(
                children: [
                  configCard,
                  const SizedBox(height: 16),
                  volumeCard,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Encrypted Sessions Ledger
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Athena Session Log' : 'Daftar Sesi Chatbot Athena',
                  subtitle: isEn
                      ? 'Active & completed sessions with latency and crisis guardrail status'
                      : 'Sesi aktif & selesai beserta latensi respons dan status guardrail krisis',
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
                        DataColumn(label: Text('Sesi')),
                        DataColumn(label: Text('Pengguna')),
                        DataColumn(label: Text('Topik (Metadata)')),
                        DataColumn(label: Text('Pesan')),
                        DataColumn(label: Text('Latensi')),
                        DataColumn(label: Text('Guardrail')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Aksi')),
                      ],
                      rows: store.athenaSessions.map((s) {
                        return DataRow(
                          cells: [
                            DataCell(Text('#${s.id}')),
                            DataCell(Text(s.userName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(s.topicPreview)),
                            DataCell(Text('${s.messageCount} pesan')),
                            DataCell(Text('${s.avgResponseMs} ms')),
                            DataCell(
                              s.hasCrisisFlag
                                  ? const StatusBadge(
                                      label: 'Eskalasi Aktif',
                                      color: Color(0xFFD97706),
                                      backgroundColor: AdminColors.warningSoft,
                                    )
                                  : const StatusBadge(
                                      label: 'Aman',
                                      color: Color(0xFF059669),
                                      backgroundColor: AdminColors.successSoft,
                                    ),
                            ),
                            DataCell(StatusBadge.fromStatus(s.status)),
                            DataCell(
                              s.status == 'aktif'
                                  ? TextButton(
                                      onPressed: () => store.closeAthenaSession(s.id),
                                      child: const Text('Tutup Sesi'),
                                    )
                                  : Text(
                                      formatAdminDateTime(s.waktuTerakhir),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AdminColors.textMuted(isDark),
                                      ),
                                    ),
                            ),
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
