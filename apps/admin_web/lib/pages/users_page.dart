import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../models/admin_models.dart';
import '../services/admin_store.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Pengguna: Total pengguna, manajemen Role (Admin/User), dan Activity Log.
class UsersPage extends StatefulWidget {
  final AdminStore store;

  const UsersPage({super.key, required this.store});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  int _tabIndex = 0; // 0: Daftar & Role, 1: Activity Log, 2: Riwayat Login
  String _search = '';
  String _roleFilter = 'semua';
  String _statusFilter = 'semua';
  String _auditActionFilter = 'semua';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final failedLogins =
        store.loginHistory.where((l) => l.statusLogin == 'gagal').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn
                ? 'User Management, Roles & Activity Log'
                : 'Pengguna, Role & Activity Log',
            subtitle: isEn
                ? 'Monitor user growth, assign admin/user roles, and audit platform activity'
                : 'Pantau total pengguna, kelola role (Admin/User), serta lacak audit log & riwayat login',
            actions: [
              ElevatedButton.icon(
                onPressed: () => _showAddUserDialog(context),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(isEn ? 'Add Account' : 'Tambah Akun'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // KPI Summary
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1000
                  ? 4
                  : constraints.maxWidth >= 600
                      ? 2
                      : 1;
              final kpis = [
                KpiStatCard(
                  title: isEn ? 'Total Users' : 'Total Pengguna',
                  value: '${store.totalUsers}',
                  subtitle:
                      '${store.activeUsersCount} ${isEn ? 'active accounts' : 'akun aktif'}',
                  icon: Icons.groups_rounded,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Role Distribution' : 'Pembagian Role',
                  value: '${store.adminUsersCount} / ${store.regularUsersCount}',
                  subtitle: 'Admin / User',
                  icon: Icons.admin_panel_settings_rounded,
                  accentColor: AdminColors.purple,
                ),
                KpiStatCard(
                  title: 'Activity Log',
                  value: '${store.auditLogs.length}',
                  subtitle: isEn ? 'Recorded audit events' : 'Catatan audit_log',
                  icon: Icons.fact_check_rounded,
                  accentColor: AdminColors.info,
                ),
                KpiStatCard(
                  title: isEn ? 'Login Security' : 'Keamanan Login',
                  value: '${store.loginHistory.length}',
                  subtitle: '$failedLogins ${isEn ? 'failed attempts' : 'percobaan gagal'}',
                  icon: Icons.security_rounded,
                  accentColor:
                      failedLogins > 0 ? AdminColors.warning : AdminColors.success,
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

          // Tab Switcher
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TabPill(
                label: isEn
                    ? 'Users & Roles (${store.users.length})'
                    : 'Daftar Pengguna & Role (${store.users.length})',
                selected: _tabIndex == 0,
                onTap: () => setState(() => _tabIndex = 0),
              ),
              _TabPill(
                label: 'Activity Log (${store.auditLogs.length})',
                selected: _tabIndex == 1,
                onTap: () => setState(() => _tabIndex = 1),
              ),
              _TabPill(
                label: isEn
                    ? 'Login History (${store.loginHistory.length})'
                    : 'Riwayat Login (${store.loginHistory.length})',
                selected: _tabIndex == 2,
                onTap: () => setState(() => _tabIndex = 2),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (_tabIndex == 0) _buildUsersTab(isDark, isEn),
          if (_tabIndex == 1) _buildAuditLogTab(isDark, isEn),
          if (_tabIndex == 2) _buildLoginHistoryTab(isDark, isEn),
        ],
      ),
    );
  }

  Widget _buildUsersTab(bool isDark, bool isEn) {
    final filtered = widget.store.users.where((u) {
      final matchesSearch = _search.isEmpty ||
          u.nama.toLowerCase().contains(_search.toLowerCase()) ||
          (u.email ?? '').toLowerCase().contains(_search.toLowerCase()) ||
          (u.noTelepon ?? '').toLowerCase().contains(_search.toLowerCase());
      final matchesRole = _roleFilter == 'semua' || u.role == _roleFilter;
      final matchesStatus =
          _statusFilter == 'semua' || u.status == _statusFilter;
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  onChanged: (v) => setState(() => _search = v.trim()),
                  decoration: InputDecoration(
                    hintText: isEn
                        ? 'Search name, email, or phone...'
                        : 'Cari nama, email, atau nomor HP...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  ),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  DropdownButton<String>(
                    value: _roleFilter,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: 'semua',
                        child: Text(isEn ? 'All Roles' : 'Semua Role'),
                      ),
                      const DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      const DropdownMenuItem(value: 'user', child: Text('User')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _roleFilter = v);
                    },
                  ),
                  DropdownButton<String>(
                    value: _statusFilter,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: 'semua',
                        child: Text(isEn ? 'All Status' : 'Semua Status'),
                      ),
                      const DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                      const DropdownMenuItem(
                        value: 'nonaktif',
                        child: Text('Nonaktif'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _statusFilter = v);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 880),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AdminColors.surfaceElevated(isDark),
                ),
                columns: [
                  const DataColumn(label: Text('ID')),
                  DataColumn(label: Text(isEn ? 'User' : 'Pengguna')),
                  DataColumn(label: Text(isEn ? 'Contact' : 'Kontak')),
                  const DataColumn(label: Text('Platform')),
                  const DataColumn(label: Text('Streak')),
                  const DataColumn(label: Text('Role')),
                  const DataColumn(label: Text('Status')),
                  DataColumn(label: Text(isEn ? 'Actions' : 'Aksi')),
                ],
                rows: filtered.map((u) {
                  return DataRow(
                    cells: [
                      DataCell(Text('#${u.id}')),
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.nama,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Gabung: ${formatAdminDate(u.createdAt)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AdminColors.textMuted(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.email ?? '-'),
                            Text(
                              u.noTelepon ?? '-',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AdminColors.textMuted(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(u.devicePlatform.toUpperCase())),
                      DataCell(Text('${u.streak} hari')),
                      DataCell(StatusBadge.fromStatus(u.role)),
                      DataCell(StatusBadge.fromStatus(u.status)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                widget.store.toggleUserRole(u.id);
                                _showSnack(
                                  'Role ${u.nama} diperbarui',
                                );
                              },
                              icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                              label: Text(
                                u.isAdmin ? 'Jadikan User' : 'Jadikan Admin',
                              ),
                            ),
                            IconButton(
                              tooltip: u.isActive
                                  ? 'Nonaktifkan Akun'
                                  : 'Aktifkan Akun',
                              onPressed: () {
                                widget.store.toggleUserStatus(u.id);
                                _showSnack(
                                  'Status ${u.nama} diubah',
                                );
                              },
                              icon: Icon(
                                u.isActive
                                    ? Icons.block_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 19,
                                color: u.isActive
                                    ? AdminColors.danger
                                    : AdminColors.success,
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildAuditLogTab(bool isDark, bool isEn) {
    final actions = ['semua', 'CREATE', 'UPDATE', 'DELETE', 'ROLE_CHANGE', 'MODERATE', 'LOGIN'];
    final filtered = widget.store.auditLogs.where((log) {
      return _auditActionFilter == 'semua' || log.aksi == _auditActionFilter;
    }).toList();

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: actions.map((act) {
              final selected = _auditActionFilter == act;
              return ChoiceChip(
                label: Text(act == 'semua' ? (isEn ? 'All' : 'Semua') : act),
                selected: selected,
                onSelected: (_) => setState(() => _auditActionFilter = act),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          ...filtered.map((AuditLogEntry log) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AdminColors.border(isDark)),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBadge.fromStatus(log.aksi),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log.detail,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Pelaku: ${log.actorName}  •  Tabel: ${log.namaTabel} (ID: ${log.idRecord ?? '-'})  •  IP: ${log.ipAddress}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AdminColors.textMuted(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatAdminDateTime(log.waktu),
                    style: TextStyle(
                      fontSize: 12,
                      color: AdminColors.textMuted(isDark),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLoginHistoryTab(bool isDark, bool isEn) {
    return AdminCard(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 860),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              AdminColors.surfaceElevated(isDark),
            ),
            columns: [
              DataColumn(label: Text(isEn ? 'Account' : 'Akun')),
              DataColumn(label: Text(isEn ? 'Method' : 'Metode')),
              DataColumn(label: Text(isEn ? 'Device / OS' : 'Perangkat / OS')),
              DataColumn(label: Text(isEn ? 'Location & IP' : 'Lokasi & IP')),
              DataColumn(label: Text(isEn ? 'Time' : 'Waktu Login')),
              const DataColumn(label: Text('Status')),
            ],
            rows: widget.store.loginHistory.map((h) {
              return DataRow(
                cells: [
                  DataCell(Text(h.userName, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(h.metodeLogin)),
                  DataCell(
                    Text(
                      '${h.deviceName} (${h.deviceType} • ${h.osVersion}${h.browser != null ? ' • ${h.browser}' : ''})',
                    ),
                  ),
                  DataCell(Text('${h.lokasi} (${h.ipAddress})')),
                  DataCell(Text(formatAdminDateTime(h.waktuLogin))),
                  DataCell(StatusBadge.fromStatus(h.statusLogin)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String selectedRole = 'user';

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Akun Baru'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(
                        labelText: 'No. Telepon (+62...)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(labelText: 'Role Akses'),
                      items: const [
                        DropdownMenuItem(value: 'user', child: Text('User')),
                        DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedRole = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty ||
                        emailCtrl.text.trim().isEmpty) {
                      return;
                    }
                    widget.store.addUser(
                      nama: nameCtrl.text,
                      email: emailCtrl.text,
                      noTelepon: phoneCtrl.text,
                      role: selectedRole,
                    );
                    Navigator.of(dialogCtx).pop();
                    _showSnack('Akun ${nameCtrl.text.trim()} berhasil ditambahkan');
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameCtrl.dispose();
      emailCtrl.dispose();
      phoneCtrl.dispose();
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AdminColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AdminSettings.instance.isDark;
    return Material(
      color: selected ? AdminColors.primary : AdminColors.surface(isDark),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AdminColors.primary : AdminColors.border(isDark),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AdminColors.textPrimary(isDark),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
