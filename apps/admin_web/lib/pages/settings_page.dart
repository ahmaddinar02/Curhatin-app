import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/section_header.dart';

/// Halaman 2. Settings: Profil admin, tema, bahasa, konfigurasi backend Laravel, dan kebijakan modul.
class SettingsPage extends StatefulWidget {
  final AdminStore store;
  final VoidCallback onLogoutRequested;

  const SettingsPage({
    super.key,
    required this.store,
    required this.onLogoutRequested,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _apiUrlCtrl;
  late int _retentionDays;
  late bool _relaxationEnabled;
  late bool _forumAutoMod;

  @override
  void initState() {
    super.initState();
    final admin = widget.store.currentAdmin;
    final settings = AdminSettings.instance;
    _nameCtrl = TextEditingController(text: admin?.nama ?? 'Admin Curhatin');
    _emailCtrl = TextEditingController(
      text: admin?.email ?? 'admin.demo@curhatin.test',
    );
    _phoneCtrl = TextEditingController(text: admin?.noTelepon ?? '+6281100000001');
    _apiUrlCtrl = TextEditingController(text: settings.backendBaseUrl);
    _retentionDays = settings.journalTrashRetentionDays;
    _relaxationEnabled = settings.isRelaxationEnabled;
    _forumAutoMod = settings.isForumAutoModerationEnabled;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _apiUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Admin & Platform Settings' : 'Settings (Pengaturan)',
            subtitle: isEn
                ? 'Manage administrator profile, appearance, language, API endpoint, and module policies'
                : 'Kelola profil admin, tampilan tema, bahasa, endpoint API Laravel, dan kebijakan modul Curhatin',
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;

              final profileCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Administrator Profile' : 'Profil Administrator',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: isEn ? 'Full Name' : 'Nama Admin',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneCtrl,
                      decoration: InputDecoration(
                        labelText: isEn ? 'Phone Number' : 'Nomor Telepon',
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          widget.store.updateCurrentAdminProfile(
                            nama: _nameCtrl.text,
                            email: _emailCtrl.text,
                            phone: _phoneCtrl.text,
                          );
                          _showSavedSnack(
                            isEn ? 'Profile updated.' : 'Profil admin diperbarui.',
                          );
                        },
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(isEn ? 'Save Profile' : 'Simpan Profil'),
                      ),
                    ),
                  ],
                ),
              );

              final appearanceCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Appearance & Language' : 'Tampilan & Bahasa',
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isEn ? 'Theme Mode' : 'Mode Tampilan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(isEn ? 'Light' : 'Terang'),
                          selected:
                              settings.appearanceMode == AdminAppearanceMode.light,
                          onSelected: (_) =>
                              settings.setAppearanceMode(AdminAppearanceMode.light),
                        ),
                        ChoiceChip(
                          label: Text(isEn ? 'Dark' : 'Gelap'),
                          selected:
                              settings.appearanceMode == AdminAppearanceMode.dark,
                          onSelected: (_) =>
                              settings.setAppearanceMode(AdminAppearanceMode.dark),
                        ),
                        ChoiceChip(
                          label: Text(isEn ? 'Auto' : 'Otomatis'),
                          selected:
                              settings.appearanceMode == AdminAppearanceMode.auto,
                          onSelected: (_) =>
                              settings.setAppearanceMode(AdminAppearanceMode.auto),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isEn ? 'Display Language' : 'Bahasa Panel',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Bahasa Indonesia'),
                          selected: settings.language == AdminLanguage.id,
                          onSelected: (_) => settings.setLanguage(AdminLanguage.id),
                        ),
                        ChoiceChip(
                          label: const Text('English'),
                          selected: settings.language == AdminLanguage.en,
                          onSelected: (_) => settings.setLanguage(AdminLanguage.en),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Divider(color: AdminColors.border(isDark)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn ? 'Account Session' : 'Sesi Akun Aktif',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                widget.store.isDemoSession
                                    ? 'Mode Demo Admin Lokal'
                                    : 'Terhubung dengan Laravel Sanctum',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AdminColors.textMuted(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: widget.onLogoutRequested,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AdminColors.danger,
                            size: 18,
                          ),
                          label: const Text(
                            'Logout',
                            style: TextStyle(color: AdminColors.danger),
                          ),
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
                    Expanded(child: profileCard),
                    const SizedBox(width: 16),
                    Expanded(child: appearanceCard),
                  ],
                );
              }
              return Column(
                children: [
                  profileCard,
                  const SizedBox(height: 16),
                  appearanceCard,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Platform & Backend API Configuration
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn
                      ? 'Backend API & Platform Feature Flags'
                      : 'Konfigurasi API Laravel & Kebijakan Platform',
                  style: TextStyle(
                    color: AdminColors.heading(isDark),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _apiUrlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Laravel API Base URL',
                    hintText: 'http://127.0.0.1:8000/api',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Aktifkan Modul Pojok Relaksasi (Mobile & Web)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Mengatur ketersediaan menu Pojok Relaksasi pada dashboard pengguna',
                    style: TextStyle(
                      fontSize: 12,
                      color: AdminColors.textMuted(isDark),
                    ),
                  ),
                  value: _relaxationEnabled,
                  onChanged: (v) => setState(() => _relaxationEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Auto-Flagging Kata Kunci Krisis Forum Diskusi',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Otomatis menyembunyikan postingan berisiko tinggi hingga ditinjau moderator',
                    style: TextStyle(
                      fontSize: 12,
                      color: AdminColors.textMuted(isDark),
                    ),
                  ),
                  value: _forumAutoMod,
                  onChanged: (v) => setState(() => _forumAutoMod = v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Retensi Kotak Sampah Jurnal: $_retentionDays hari',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Expanded(
                      child: Slider(
                        value: _retentionDays.toDouble(),
                        min: 7,
                        max: 90,
                        divisions: 83,
                        onChanged: (v) =>
                            setState(() => _retentionDays = v.round()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        settings.updatePlatformConfig(
                          backendBaseUrl: _apiUrlCtrl.text,
                        );
                        final ok = await widget.store.checkBackendConnection();
                        if (!context.mounted) return;
                        _showSavedSnack(
                          ok
                              ? 'Koneksi Laravel API berhasil!'
                              : 'Server backend belum merespons (${settings.backendBaseUrl}).',
                        );
                      },
                      icon: const Icon(Icons.wifi_tethering_rounded, size: 18),
                      label: Text(isEn ? 'Test API' : 'Uji Koneksi API'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        settings.updatePlatformConfig(
                          backendBaseUrl: _apiUrlCtrl.text,
                          isRelaxationEnabled: _relaxationEnabled,
                          isForumAutoModerationEnabled: _forumAutoMod,
                          journalTrashRetentionDays: _retentionDays,
                        );
                        _showSavedSnack(
                          isEn
                              ? 'Platform settings saved.'
                              : 'Pengaturan platform disimpan.',
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(isEn ? 'Save Settings' : 'Simpan Pengaturan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AdminColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
