import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Halaman hasil asesmen DASS-21.
///
/// [depresi], [kecemasan], [stres] = JUMLAH MENTAH jawaban tiap kategori
/// (7 soal x nilai 0-3, rentang 0-21). Di dalam halaman ini nilainya dikali 2
/// sesuai aturan skor DASS-21 (rentang akhir 0-42).
class AssesmentHasilPage extends StatefulWidget {
  final int depresi;
  final int kecemasan;
  final int stres;

  /// Tombol "Kembali ke Beranda". Default: kembali ke halaman paling awal.
  final VoidCallback? onHome;

  /// Rekomendasi "Pojok Relaksasi".
  final VoidCallback? onRelaxation;

  /// Rekomendasi "Ngobrol dengan Teman AI".
  final VoidCallback? onChat;

  /// Rekomendasi "Konseling Profesional" (muncul bila hasil Berat / Sangat Berat).
  final VoidCallback? onCounseling;

  const AssesmentHasilPage({
    super.key,
    required this.depresi,
    required this.kecemasan,
    required this.stres,
    this.onHome,
    this.onRelaxation,
    this.onChat,
    this.onCounseling,
  });

  @override
  State<AssesmentHasilPage> createState() => _AssesmentHasilPageState();
}

class _AssesmentHasilPageState extends State<AssesmentHasilPage>
    with SingleTickerProviderStateMixin {
  // ---- Warna (selaras dengan halaman soal) ----
  static const Color _bg = Color(0xFF2E34A8);
  static const Color _lavender = Color(0xFFE3E6FF);
  static const Color _ink = Color(0xFF2E34A8);
  static const Color _card = Color(0xFF3563F0);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = <(String, _DassResult)>[
      ('Depresi', _DassResult.depresi(widget.depresi * 2)),
      ('Kecemasan', _DassResult.kecemasan(widget.kecemasan * 2)),
      ('Stress', _DassResult.stres(widget.stres * 2)),
    ];
    final worst = items
        .map((e) => e.$2.level)
        .reduce((a, b) => a.index >= b.index ? a : b);
    final needsPro = worst.index >= _Level.berat.index;

    final bars = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                  child: Text(
                    'Hasil Assesment',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                    child: Stack(
                      children: [
                        // Garis timeline
                        Positioned(
                          left: 10,
                          top: 20,
                          bottom: 20,
                          child: Container(
                            width: 3,
                            decoration: BoxDecoration(
                              color: _lavender.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ===== Status =====
                            _reveal(0, const _SectionPill('Status Kondisi Psikologis')),
                            const SizedBox(height: 12),
                            _reveal(1, _statusCard(items, worst)),
                            const SizedBox(height: 26),

                            // ===== Rincian skor =====
                            _reveal(2, const _SectionPill('Rincian skor')),
                            const SizedBox(height: 12),
                            _reveal(3, _scoreCard(items, bars)),
                            const SizedBox(height: 26),

                            // ===== Rekomendasi =====
                            _reveal(4, const _SectionPill('Rekomendasi untuk Anda')),
                            const SizedBox(height: 12),
                            _reveal(5, _recoCard(needsPro)),
                            const SizedBox(height: 26),

                            // ===== Kembali =====
                            _reveal(6, _homeButton(context)),
                            const SizedBox(height: 18),
                            Padding(
                              padding: const EdgeInsets.only(left: 36, right: 8),
                              child: Text(
                                'Hasil ini adalah skrining awal, bukan diagnosis. '
                                'Untuk penilaian yang tepat, konsultasikan dengan '
                                'tenaga profesional.',
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  height: 1.55,
                                  color: Colors.white.withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Animasi masuk bertahap ----------
  Widget _reveal(int i, Widget child) {
    final start = math.min(i * 0.11, 0.7);
    final anim = CurvedAnimation(
      parent: _c,
      curve: Interval(start, start + 0.3, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(anim),
        child: child,
      ),
    );
  }

  // ---------- Kartu status ----------
  Widget _statusCard(List<(String, _DassResult)> items, _Level worst) {
    return _BlueCard(
      child: Column(
        children: [
          _WhitePill(
            child: Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(fontSize: 12, color: _ink),
                children: [
                  const TextSpan(text: 'Kondisi Anda Cenderung: '),
                  TextSpan(
                    text: worst.condition,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          _WhitePill(
            child: Text(
              _detectedText(items, worst),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _detectedText(List<(String, _DassResult)> items, _Level worst) {
    if (worst == _Level.normal) {
      return 'Tidak ada tanda yang perlu dikhawatirkan';
    }
    final names = items
        .where((e) => e.$2.level == worst)
        .map((e) => e.$1.toLowerCase())
        .toList();
    final joined = names.length > 1
        ? '${names.sublist(0, names.length - 1).join(', ')} dan ${names.last}'
        : names.first;
    return 'Terdeteksi $joined tingkat ${worst.label.toLowerCase()}';
  }

  // ---------- Kartu rincian skor ----------
  Widget _scoreCard(List<(String, _DassResult)> items, Animation<double> t) {
    return _BlueCard(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _ScoreRow(name: items[i].$1, result: items[i].$2, t: t),
            if (i != items.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  // ---------- Kartu rekomendasi ----------
  Widget _recoCard(bool needsPro) {
    final recos = <_Reco>[
      if (needsPro)
        _Reco(
          icon: Icons.health_and_safety_outlined,
          title: 'Konseling Profesional',
          subtitle: 'Bicara dengan konselor atau tenaga profesional',
          onTap: widget.onCounseling,
        ),
      _Reco(
        icon: Icons.spa_outlined,
        title: 'Pojok Relaksasi',
        subtitle: 'Coba latihan pernapasan 4-7-8',
        onTap: widget.onRelaxation,
      ),
      _Reco(
        icon: Icons.forum_outlined,
        title: 'Ngobrol dengan Teman AI',
        subtitle: 'Curhat bebas 24/7 tanpa cemas',
        onTap: widget.onChat,
      ),
    ];

    return _BlueCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < recos.length; i++) ...[
            _RecoItem(reco: recos[i]),
            if (i != recos.length - 1) const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  // ---------- Tombol kembali ----------
  Widget _homeButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: _lavender,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: widget.onHome ??
              () => Navigator.of(context).popUntil((r) => r.isFirst),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.home_rounded, size: 18, color: _ink),
                const SizedBox(width: 8),
                Text(
                  'Kembali ke Beranda',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 16, color: _ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------- Komponen UI ----------

class _SectionPill extends StatelessWidget {
  final String text;
  const _SectionPill(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
      decoration: BoxDecoration(
        color: _AssesmentHasilPageState._lavender,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: _AssesmentHasilPageState._ink,
        ),
      ),
    );
  }
}

class _BlueCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _BlueCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(left: 22),
      padding: padding,
      decoration: BoxDecoration(
        color: _AssesmentHasilPageState._card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _WhitePill extends StatelessWidget {
  final Widget child;
  const _WhitePill({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String name;
  final _DassResult result;
  final Animation<double> t;

  const _ScoreRow({
    required this.name,
    required this.result,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final target = math.max(result.score / 42, 0.05).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 13,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: AnimatedBuilder(
              animation: t,
              builder: (_, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: target * t.value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: result.level.barColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 82,
          child: Text(
            '${result.level.label} (${result.score})',
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Reco {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _Reco({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
}

class _RecoItem extends StatelessWidget {
  final _Reco reco;
  const _RecoItem({required this.reco});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(reco.icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                reco.title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Material(
          color: _AssesmentHasilPageState._lavender,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: reco.onTap ??
                () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur segera hadir')),
                    ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      reco.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _AssesmentHasilPageState._ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: _AssesmentHasilPageState._ink,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// ---------- Logika tingkat keparahan DASS-21 ----------

enum _Level {
  normal,
  ringan,
  sedang,
  berat,
  sangatBerat;

  String get label => switch (this) {
        normal => 'Normal',
        ringan => 'Ringan',
        sedang => 'Sedang',
        berat => 'Berat',
        sangatBerat => 'Sangat Berat',
      };

  /// Ringkasan kondisi keseluruhan (berdasarkan kategori terberat).
  String get condition => switch (this) {
        normal => 'Baik',
        ringan => 'Biasa',
        sedang => 'Perlu Perhatian',
        berat => 'Perlu Dukungan',
        sangatBerat => 'Perlu Dukungan Segera',
      };

  Color get barColor => switch (this) {
        normal => const Color(0xFF7CE8A0),
        ringan => const Color(0xFFFFD66B),
        sedang => const Color(0xFFFFA45C),
        berat => const Color(0xFFFF7A7A),
        sangatBerat => const Color(0xFFFF4D4D),
      };
}

class _DassResult {
  final int score; // sudah dikali 2 (0-42)
  final _Level level;

  const _DassResult(this.score, this.level);

  // Batas atas tiap tingkat: [normal, ringan, sedang, berat]; sisanya sangat berat.
  static _DassResult _build(int score, List<int> cutoffs) {
    var index = cutoffs.length;
    for (var i = 0; i < cutoffs.length; i++) {
      if (score <= cutoffs[i]) {
        index = i;
        break;
      }
    }
    return _DassResult(score, _Level.values[index]);
  }

  factory _DassResult.depresi(int s) => _build(s, const [9, 13, 20, 27]);
  factory _DassResult.kecemasan(int s) => _build(s, const [7, 9, 14, 19]);
  factory _DassResult.stres(int s) => _build(s, const [14, 18, 25, 33]);
}