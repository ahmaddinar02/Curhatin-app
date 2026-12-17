import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';

/// Halaman autentikasi Admin Web Curhatin.
/// Mendukung login via API Laravel (/api/login + validasi role admin) serta Mode Demo Admin.
class AdminLoginPage extends StatefulWidget {
  final AdminStore store;

  const AdminLoginPage({super.key, required this.store});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _identifierCtrl = TextEditingController(text: 'admin.demo@curhatin.test');
  final _passwordCtrl = TextEditingController(text: 'admin123');
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await widget.store.login(
      identifier: _identifierCtrl.text,
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (result['success'] != true) {
        _errorMessage = result['message']?.toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 920;

    return Scaffold(
      backgroundColor: AdminColors.scaffoldBg(isDark),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1020),
              child: Container(
                decoration: BoxDecoration(
                  color: AdminColors.surface(isDark),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AdminColors.border(isDark)),
                  boxShadow: [
                    BoxShadow(
                      color: AdminColors.primaryDark.withValues(alpha: 0.08),
                      blurRadius: 32,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: isWide
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 5, child: _buildBrandHero(isEn)),
                            Expanded(
                              flex: 5,
                              child: _buildLoginForm(isDark, isEn),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildBrandHero(isEn, compact: true),
                          _buildLoginForm(isDark, isEn),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHero(bool isEn, {bool compact = false}) {
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 36),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1E52),
            Color(0xFF14358A),
            Color(0xFF2B6FDE),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo_curhatin_putih.png',
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text(
                  'Curhatin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'ADMIN WEB',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 20 : 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Image.asset(
                      'assets/images/maskot.png',
                      height: 120,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.admin_panel_settings_rounded,
                        size: 72,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              Text(
                isEn
                    ? 'Control Center for Curhatin Mental Health Platform'
                    : 'Pusat Kendali Ekosistem Kesehatan Mental Curhatin',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              _heroFeature(
                Icons.people_alt_outlined,
                isEn
                    ? 'User access control, roles & audit activity logs'
                    : 'Kelola total pengguna, role admin/user, dan activity log',
              ),
              _heroFeature(
                Icons.shield_outlined,
                isEn
                    ? 'Forum moderation, DASS-21 assessments & privacy-first journals'
                    : 'Moderasi forum, asesmen DASS-21, dan privasi jurnal digital',
              ),
              _heroFeature(
                Icons.auto_awesome_outlined,
                isEn
                    ? 'Relaxation content curation & Athena AI safety guardrails'
                    : 'Kurasi Pojok Relaksasi, Mood Tracker, dan Athena AI',
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 24),
          Text(
            '© 2026 Curhatin Platform • Ruang Aman Untuk Setiap Cerita',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroFeature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AdminColors.skyAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(bool isDark, bool isEn) {
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isEn ? 'Sign In to Admin Panel' : 'Masuk ke Halaman Admin',
            style: TextStyle(
              color: AdminColors.heading(isDark),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isEn
                ? 'Only accounts with the admin role are permitted to manage platform operations.'
                : 'Hanya akun dengan role admin yang diizinkan mengakses dashboard manajemen.',
            style: TextStyle(
              color: AdminColors.textMuted(isDark),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          if (_errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminColors.dangerSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AdminColors.danger.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AdminColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          Text(
            isEn ? 'Admin Email / Name' : 'Email / Nama Admin',
            style: TextStyle(
              color: AdminColors.textPrimary(isDark),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _identifierCtrl,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              hintText: 'admin.demo@curhatin.test',
              prefixIcon: Icon(Icons.admin_panel_settings_outlined, size: 20),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            isEn ? 'Password' : 'Kata Sandi',
            style: TextStyle(
              color: AdminColors.textPrimary(isDark),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            onSubmitted: (_) => _submitLogin(),
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitLogin,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login_rounded, size: 19),
              label: Text(
                _isSubmitting
                    ? (isEn ? 'Verifying...' : 'Memverifikasi...')
                    : (isEn ? 'Sign In' : 'Masuk Dashboard'),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: _isSubmitting ? null : () => widget.store.loginAsDemo(),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(
                isEn
                    ? 'Quick Access (Demo Admin Mode)'
                    : 'Masuk Cepat (Mode Demo Admin)',
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AdminColors.surfaceElevated(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border(isDark)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AdminColors.accentBlue(isDark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isEn
                        ? 'Demo credentials: admin.demo@curhatin.test / admin123'
                        : 'Akun demo: admin.demo@curhatin.test / admin123 (terhubung ke Laravel jika server aktif)',
                    style: TextStyle(
                      color: AdminColors.textMuted(isDark),
                      fontSize: 11.5,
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
