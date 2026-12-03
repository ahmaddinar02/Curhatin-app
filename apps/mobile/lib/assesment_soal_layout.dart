import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Layout bersama untuk semua halaman soal (assesment_soal1 ... soal21).

const int kAssesmentTotal = 21;

/// Menyimpan jawaban dari semua halaman soal. Objek yang SAMA dioper dari
/// soal ke soal, jadi jawaban tidak hilang saat pengguna menekan "Sebelumnya".
class AssesmentSession {
  /// Nilai jawaban 0-3 (null = belum dijawab), index 0 = soal 1.
  final List<int?> values = List<int?>.filled(kAssesmentTotal, null);

  /// Kategori tiap soal: 'D' (Depresi), 'A' (Kecemasan), 'S' (Stres).
  final List<String> types = List<String>.filled(kAssesmentTotal, '');

  /// Skor DASS-21 (jumlah x 2) per kategori.
  Map<String, int> get scores {
    int d = 0, a = 0, s = 0;
    for (int i = 0; i < kAssesmentTotal; i++) {
      final v = values[i] ?? 0;
      switch (types[i]) {
        case 'D':
          d += v;
        case 'A':
          a += v;
        case 'S':
          s += v;
      }
    }
    return {'depresi': d * 2, 'kecemasan': a * 2, 'stres': s * 2};
  }
}

/// Pindah halaman dengan transisi geser + fade (dipakai semua soal).
Future<T?> pushAssesmentPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class AssesmentQuestionLayout extends StatefulWidget {
  /// Nomor soal (mulai dari 1).
  final int number;

  /// Teks pertanyaan. Pakai '\n' untuk memenggal baris persis seperti desain.
  final String question;

  /// Kategori soal untuk penilaian: 'D', 'A', atau 'S'.
  final String type;

  final AssesmentSession session;

  /// null = tombol "Sebelumnya" disembunyikan (dipakai di soal 1).
  final VoidCallback? onBack;

  /// Dipanggil saat "Selanjutnya" / "Selesai" ditekan (setelah ada jawaban).
  final VoidCallback onNext;

  const AssesmentQuestionLayout({
    super.key,
    required this.number,
    required this.question,
    required this.type,
    required this.session,
    required this.onNext,
    this.onBack,
  });

  @override
  State<AssesmentQuestionLayout> createState() =>
      _AssesmentQuestionLayoutState();
}

class _Option {
  final int value;
  final String title;
  final String desc;
  const _Option(this.value, this.title, this.desc);
}

const List<_Option> _options = [
  _Option(0, 'Tidak pernah', 'Tidak sesuai dengan saya sama sekali'),
  _Option(1, 'Kadang-kadang', 'Sesuai sampai tingkat tertentu'),
  _Option(2, 'Sering', 'Sesuai sampai batas yang cukup nyata'),
  _Option(3, 'Hampir selalu', 'Sangat sesuai dengan yang saya alami'),
];

class _AssesmentQuestionLayoutState extends State<AssesmentQuestionLayout> {
  // ---- Frame desain ----
  static const double _frameW = 351;
  static const double _frameH = 759;

  // ---- Warna ----
  static const Color _bg = Color(0xFF3035A7);
  static const Color _navy = Color(0xFF2B3A9E);
  static const Color _track = Color(0xFFDDE1F7);
  static const Color _textDark = Color(0xFF14142B);
  static const Color _textGrey = Color(0xFF4B4B5E);
  static const Color _border = Color(0xFFE2E3EA);
  static const Color _lavender = Color(0xFFE3E6FA);
  static const Color _lavenderDark = Color(0xFFD1D6F8);

  int get _idx => widget.number - 1;
  int? get _selected => widget.session.values[_idx];
  bool get _hasAnswer => _selected != null;
  bool get _isLast => widget.number == kAssesmentTotal;
  int get _percent => ((widget.number / kAssesmentTotal) * 100).round();

  void _select(int value) {
    setState(() {
      widget.session.values[_idx] = value;
      widget.session.types[_idx] = widget.type;
    });
  }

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
          top: 21 * s,
          left: 0,
          right: 0,
          child: Text(
            'Asessment Mandiri',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20 * s,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ),

        // ===== Kartu progress =====
        Positioned(
          top: 75 * s,
          left: 19 * s,
          width: 313 * s,
          height: 74 * s,
          child: _buildProgressCard(s),
        ),

        // ===== Kartu pertanyaan =====
        Positioned(
          top: 178 * s,
          left: 19 * s,
          width: 313 * s,
          height: 385 * s,
          child: _buildQuestionCard(s),
        ),

        // ===== Tombol Sebelumnya (hanya soal 2 dst.) =====
        if (widget.onBack != null)
          Positioned(
            top: 606 * s,
            left: 21 * s,
            child: _PillButton(
              scale: s,
              width: 132,
              label: 'Sebelumnya',
              icon: Icons.arrow_back_rounded,
              iconFirst: true,
              color: Colors.white,
              onTap: widget.onBack,
            ),
          ),

        // ===== Tombol Selanjutnya =====
        Positioned(
          top: 606 * s,
          right: 17 * s,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: _hasAnswer ? 1 : 0.65,
            child: _PillButton(
              scale: s,
              width: 132,
              label: _isLast ? 'Selesai' : 'Selanjutnya',
              icon: _isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
              iconFirst: false,
              color: _lavender,
              onTap: _hasAnswer ? widget.onNext : null,
            ),
          ),
        ),

        // ===== Bottom navigation =====
        Positioned(
          top: 693 * s,
          left: 33.5 * s,
          width: 284 * s,
          height: 50 * s,
          child: _BottomNav(scale: s, currentIndex: 1, onTap: _onNavTap),
        ),
      ],
    );
  }

  void _onNavTap(int i) {
    // TODO: 0 = Beranda, 1 = Aktivitas (halaman ini), 2 = Profil.
  }

  // ------------------------------------------------------------------
  Widget _buildProgressCard(double s) {
    return Container(
      decoration: _cardDecoration(s, radius: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 14 * s,
            top: 13 * s,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${widget.number}',
                    style: GoogleFonts.poppins(
                      fontSize: 11 * s,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  TextSpan(
                    text: '/ $kAssesmentTotal',
                    style: GoogleFonts.poppins(
                      fontSize: 11 * s,
                      fontWeight: FontWeight.w400,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(height: 1.3),
            ),
          ),
          Positioned(
            left: 14 * s,
            right: 14 * s,
            top: 36 * s,
            height: 7 * s,
            child: LayoutBuilder(
              builder: (context, c) {
                final fill = c.maxWidth * (widget.number / kAssesmentTotal);
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: _track,
                        borderRadius: BorderRadius.circular(10 * s),
                      ),
                    ),
                    Container(
                      width: fill,
                      decoration: BoxDecoration(
                        color: _navy,
                        borderRadius: BorderRadius.circular(10 * s),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            left: 14 * s,
            right: 14 * s,
            top: 49 * s,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Skrining DASS-21 Mahasiswa',
                  style: GoogleFonts.poppins(
                    fontSize: 8.5 * s,
                    fontWeight: FontWeight.w400,
                    color: _textGrey,
                    height: 1.3,
                  ),
                ),
                Text(
                  '$_percent% Selesai',
                  style: GoogleFonts.poppins(
                    fontSize: 8.5 * s,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  Widget _buildQuestionCard(double s) {
    final qStyle = GoogleFonts.poppins(
      fontSize: 15.5 * s,
      fontWeight: FontWeight.w600,
      color: _textDark,
      height: 1.3,
    );

    return Container(
      decoration: _cardDecoration(s, radius: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 16 * s,
            top: 17 * s,
            child: Text(
              'PERTANYAAN ${widget.number}',
              style: GoogleFonts.poppins(
                fontSize: 9 * s,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2 * s,
                color: _textDark,
                height: 1.3,
              ),
            ),
          ),

          // Nomor + teks (hanging indent)
          Positioned(
            left: 20 * s,
            top: 38 * s,
            right: 8 * s,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: (widget.number >= 10 ? 22 : 16) * s,
                  child: Text('${widget.number}.', style: qStyle),
                ),
                Expanded(child: Text(widget.question, style: qStyle)),
              ],
            ),
          ),

          for (int i = 0; i < _options.length; i++)
            Positioned(
              left: 16 * s,
              top: (135 + i * 59.7) * s,
              width: 281 * s,
              height: 52 * s,
              child: _OptionTile(
                scale: s,
                option: _options[i],
                selected: _selected == _options[i].value,
                onTap: () => _select(_options[i].value),
              ),
            ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(double s, {required double radius}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius * s),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          blurRadius: 8 * s,
          offset: Offset(0, 3 * s),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------------
class _PillButton extends StatelessWidget {
  final double scale;
  final double width;
  final String label;
  final IconData icon;
  final bool iconFirst;
  final Color color;
  final VoidCallback? onTap;

  const _PillButton({
    required this.scale,
    required this.width,
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const dark = _AssesmentQuestionLayoutState._textDark;
    final iconWidget = Icon(icon, size: 15 * s, color: dark);
    final textWidget = Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12 * s,
        fontWeight: FontWeight.w600,
        color: dark,
      ),
    );

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(30 * s),
      elevation: color == Colors.white ? 2 * s : 0,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(30 * s),
        onTap: onTap,
        child: SizedBox(
          width: width * s,
          height: 40 * s,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: iconFirst
                ? [iconWidget, SizedBox(width: 6 * s), textWidget]
                : [textWidget, SizedBox(width: 6 * s), iconWidget],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
class _OptionTile extends StatelessWidget {
  final double scale;
  final _Option option;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.scale,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const navy = _AssesmentQuestionLayoutState._navy;

    return Material(
      color: selected ? const Color(0xFFEEF0FF) : Colors.white,
      borderRadius: BorderRadius.circular(12 * s),
      child: InkWell(
        borderRadius: BorderRadius.circular(12 * s),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12 * s),
            border: Border.all(
              color: selected ? navy : _AssesmentQuestionLayoutState._border,
              width: selected ? 1.4 * s : 1 * s,
            ),
            boxShadow: selected
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 3 * s,
                      offset: Offset(0, 1 * s),
                    ),
                  ],
          ),
          child: Row(
            children: [
              SizedBox(width: 12 * s),
              Container(
                width: 22 * s,
                height: 22 * s,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? navy : Colors.transparent,
                  border: Border.all(
                    color: selected ? navy : const Color(0xFFBDBDC8),
                    width: 1.2 * s,
                  ),
                ),
                child: Text(
                  '${option.value}',
                  style: GoogleFonts.poppins(
                    fontSize: 9 * s,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white : const Color(0xFF6B6B7B),
                  ),
                ),
              ),
              SizedBox(width: 12 * s),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: GoogleFonts.poppins(
                        fontSize: 12 * s,
                        fontWeight: FontWeight.w600,
                        color: _AssesmentQuestionLayoutState._textDark,
                        height: 1.25,
                      ),
                    ),
                    Text(
                      option.desc,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5 * s,
                        fontWeight: FontWeight.w400,
                        color: _AssesmentQuestionLayoutState._textGrey,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        color: _AssesmentQuestionLayoutState._lavender,
        borderRadius: BorderRadius.circular(26 * s),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8 * s,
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
                    width: 64 * s,
                    height: 36 * s,
                    decoration: BoxDecoration(
                      color: i == currentIndex
                          ? _AssesmentQuestionLayoutState._lavenderDark
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18 * s),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _items[i].icon,
                          size: 16 * s,
                          color: _AssesmentQuestionLayoutState._navy,
                        ),
                        SizedBox(height: 1 * s),
                        Text(
                          _items[i].label,
                          style: GoogleFonts.poppins(
                            fontSize: 7.5 * s,
                            fontWeight: i == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _AssesmentQuestionLayoutState._textDark,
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