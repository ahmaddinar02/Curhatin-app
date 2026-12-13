import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Halaman "Profil Saya" Curhatin.
///
/// Semua elemen diposisikan ABSOLUT dalam "px frame desain" 295 x 752
/// (hasil ukur dari gambar UI), lalu diskalakan ke layar.
/// Bottom navigation memakai gaya pill (Beranda, Aktivitas, Profil).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // ---- Frame desain ----
  static const double _frameW = 295;
  static const double _frameH = 752;

  // ---- Data profil ----
  static const String _name = 'Cici';
  static const String _email = 'cici.student@university.ac.id';

  // ---- Warna ----
  static const Color _bg = Color(0xFFF6F7FB);
  static const Color _indigo = Color(0xFF3B4BC7);
  static const Color _textDark = Color(0xFF1B1B2F);
  static const Color _textGrey = Color(0xFF55556A);
  static const Color _chevron = Color(0xFF8A94C8);

  bool _reminderOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final padding = MediaQuery.of(context).padding;
          final availW = constraints.maxWidth;
          final availH = constraints.maxHeight - padding.top - padding.bottom;
          final s = math.min(availW / _frameW, availH / _frameH);

          return SafeArea(
            child: Center(
              child: SizedBox(
                width: _frameW * s,
                height: _frameH * s,
                child: _buildContent(s),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(double s) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ===== Judul =====
        Positioned(
          top: 28 * s,
          left: 0,
          right: 0,
          child: Text(
            'Profil Saya',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16 * s,
              fontWeight: FontWeight.w700,
              color: _textDark,
              height: 1.3,
            ),
          ),
        ),

        // ===== Avatar =====
        Positioned(
          top: 59 * s,
          left: (_frameW - 58) / 2 * s,
          child: Container(
            width: 58 * s,
            height: 58 * s,
            decoration: const BoxDecoration(
              color: Color(0xFF3A49C9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_rounded,
              size: 28 * s,
              color: const Color(0xFF8E9BE0),
            ),
          ),
        ),

        // ===== Nama =====
        Positioned(
          top: 120 * s,
          left: 0,
          right: 0,
          child: Text(
            _name,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14 * s,
              fontWeight: FontWeight.w700,
              color: _textDark,
              height: 1.3,
            ),
          ),
        ),

        // ===== Email =====
        Positioned(
          top: 137 * s,
          left: 0,
          right: 0,
          child: Text(
            _email,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5 * s,
              fontWeight: FontWeight.w400,
              color: _textGrey,
              height: 1.3,
            ),
          ),
        ),

        // ===== Chip Mode Anonim =====
        Positioned(
          top: 155 * s,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              height: 18 * s,
              padding: EdgeInsets.symmetric(horizontal: 10 * s),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E6FB),
                borderRadius: BorderRadius.circular(9 * s),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_rounded, size: 8 * s, color: const Color(0xFF8A7A4A)),
                  SizedBox(width: 3 * s),
                  Text(
                    'Mode Anonim Aktif',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 8.5 * s,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF3D4AAE),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // ===== Kartu statistik =====
        Positioned(
          top: 183 * s,
          left: 16 * s,
          width: 263 * s,
          height: 65 * s,
          child: _buildStatsCard(s),
        ),

        // ===== Aktivitas & Privasi =====
        _sectionTitle(s, top: 259, text: 'Aktivitas & Privasi'),
        _tile(s, top: 282, emoji: '📊', title: 'Hasil Asesmen DASS-21', onTap: () {}),
        _tile(s, top: 327, emoji: '🔐', title: 'Pengaturan Sandi & PIN Jurnal', onTap: () {}),
        _tile(s, top: 371, emoji: '🎯', title: 'Topik & Target Kesehatan Mental', onTap: () {}),

        // ===== Pengaturan Aplikasi =====
        _sectionTitle(s, top: 419, text: 'Pengaturan Aplikasi'),
        _tile(
          s,
          top: 442,
          emoji: '🔔',
          title: 'Pengingat Mood & Jurnal Harian',
          trailing: _Toggle(
            scale: s,
            value: _reminderOn,
            onChanged: (v) => setState(() => _reminderOn = v),
          ),
        ),
        _tile(s, top: 487, emoji: '🎧', title: 'Suara Latar & Audio Relaksasi', onTap: () {}),

        // ===== Pusat Bantuan =====
        _sectionTitle(s, top: 537, text: 'Pusat Bantuan'),
        _tile(s, top: 559, emoji: '💬', title: 'Bantuan & FAQ', onTap: () {}),
        _tile(
          s,
          top: 604,
          height: 39,
          emoji: '🆘',
          title: 'Kontak Bantuan Darurat (24/7)',
          background: const Color(0xFFFDE0E0),
          titleColor: const Color(0xFFD62828),
          showChevron: false,
          shadow: false,
          onTap: () {},
        ),

        // ===== Keluar Akun =====
        Positioned(
          top: 651 * s,
          left: 16 * s,
          width: 263 * s,
          height: 32 * s,
          child: Material(
            color: const Color(0xFFE7E9F2),
            borderRadius: BorderRadius.circular(16 * s),
            child: InkWell(
              borderRadius: BorderRadius.circular(16 * s),
              onTap: () {
                // TODO: proses logout.
              },
              child: Center(
                child: Text(
                  'Keluar Akun',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5 * s,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF8A8DA0),
                  ),
                ),
              ),
            ),
          ),
        ),

        // ===== Bottom navigation (pill) =====
        Positioned(
          top: 694 * s,
          left: 16 * s,
          width: 263 * s,
          height: 46 * s,
          child: _BottomNav(scale: s, currentIndex: 2, onTap: _onNavTap),
        ),
      ],
    );
  }

  void _onNavTap(int i) {
    // TODO: 0 = Beranda, 1 = Aktivitas, 2 = Profil (halaman ini).
  }

  // ------------------------------------------------------------------
  Widget _buildStatsCard(double s) {
    Widget stat(String emoji, String value, String label) {
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: TextStyle(fontSize: 13 * s, height: 1.2)),
                SizedBox(width: 4 * s),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15 * s,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2 * s),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 8 * s,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ],
        ),
      );
    }

    Widget divider() => Container(
          width: 1 * s,
          height: 30 * s,
          color: Colors.white.withValues(alpha: 0.25),
        );

    return Container(
      decoration: BoxDecoration(
        color: _indigo,
        borderRadius: BorderRadius.circular(16 * s),
      ),
      child: Row(
        children: [
          stat('🔥', '7', 'Hari Streak'),
          divider(),
          stat('📖', '12', 'Jurnal Ditulis'),
          divider(),
          stat('🧘', '5', 'Sesi Relaksasi'),
        ],
      ),
    );
  }

  Widget _sectionTitle(double s, {required double top, required String text}) {
    return Positioned(
      top: top * s,
      left: 16 * s,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12 * s,
          fontWeight: FontWeight.w700,
          color: _textDark,
          height: 1.3,
        ),
      ),
    );
  }

  Widget _tile(
    double s, {
    required double top,
    required String emoji,
    required String title,
    double height = 40,
    Widget? trailing,
    VoidCallback? onTap,
    Color background = Colors.white,
    Color titleColor = _textDark,
    bool showChevron = true,
    bool shadow = true,
  }) {
    return Positioned(
      top: top * s,
      left: 16 * s,
      width: 263 * s,
      height: height * s,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10 * s),
          boxShadow: shadow
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6 * s,
                    offset: Offset(0, 2 * s),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10 * s),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14 * s),
              child: Row(
                children: [
                  SizedBox(
                    width: 16 * s,
                    child: Text(
                      emoji,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12 * s),
                    ),
                  ),
                  SizedBox(width: 12 * s),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5 * s,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                  ),
                  if (trailing != null)
                    trailing
                  else if (showChevron)
                    Icon(Icons.chevron_right_rounded, size: 16 * s, color: _chevron),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Toggle (switch) biru
// ----------------------------------------------------------------------
class _Toggle extends StatelessWidget {
  final double scale;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _Toggle({
    required this.scale,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 30 * s,
        height: 17 * s,
        padding: EdgeInsets.all(2 * s),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? _ProfilePageState._indigo : const Color(0xFFCDD0E0),
          borderRadius: BorderRadius.circular(10 * s),
        ),
        child: Container(
          width: 13 * s,
          height: 13 * s,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Bottom navigation (pill): Beranda, Aktivitas, Profil
// ----------------------------------------------------------------------
class _BottomNav extends StatelessWidget {
  final double scale;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.scale,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color _navy = Color(0xFF2B3A9E);
  static const Color _pill = Color(0xFFE6E9FA);
  static const Color _chip = Color(0xFFD3D8F7);
  static const Color _text = Color(0xFF14142B);

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_outlined, label: 'Beranda'),
    (icon: Icons.insights_rounded, label: 'Aktivitas'),
    (icon: Icons.person_outline_rounded, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      decoration: BoxDecoration(
        color: _pill,
        borderRadius: BorderRadius.circular(24 * s),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.18),
            blurRadius: 10 * s,
            offset: Offset(0, 3 * s),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int i = 0; i < _items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Center(
                  child: Container(
                    width: 62 * s,
                    height: 34 * s,
                    decoration: BoxDecoration(
                      color: i == currentIndex ? _chip : Colors.transparent,
                      borderRadius: BorderRadius.circular(17 * s),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].icon, size: 16 * s, color: _navy),
                        SizedBox(height: 1 * s),
                        Text(
                          _items[i].label,
                          style: GoogleFonts.poppins(
                            fontSize: 7.5 * s,
                            fontWeight: i == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _text,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}