import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../theme/relaxation_theme.dart';
import 'breathing_page.dart';
import 'meditation_session_page.dart';
import 'music_relaxation_page.dart';
import 'story_reading_page.dart';
import 'story_room_page.dart';

/// Halaman awal fitur Meditasi dengan pilihan durasi 3, 5, atau 10 menit (Gambar 1).
class MeditationPage extends StatefulWidget {
  final Duration sessionTickDuration;
  final int? overrideSessionSeconds;

  const MeditationPage({
    super.key,
    this.sessionTickDuration = const Duration(seconds: 1),
    this.overrideSessionSeconds,
  });

  @override
  State<MeditationPage> createState() => _MeditationPageState();
}

class _MeditationPageState extends State<MeditationPage> {
  static const Color _navyDeep = Color(0xFF002677);
  List<int> _durationOptions = const [3, 5, 10];
  List<String> _ambientSounds = const [
    'Suara Alam',
    'Hujan Tenang',
    'Angin Hutan',
  ];
  int? _primaryMaterialId;
  String _sessionTitle = 'Lepaskan Cemas & Stres';

  int _selectedMinutes = 10;

  @override
  void initState() {
    super.initState();
    _fetchMeditationData();
  }

  Future<void> _fetchMeditationData() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getRelaxationMeditation();
    if (!mounted || res['success'] != true) return;

    final rawDurations = res['duration_options'];
    final rawSounds = res['ambient_sounds'];
    final rawMaterials = res['data'];

    setState(() {
      if (rawDurations is List && rawDurations.isNotEmpty) {
        final parsed = rawDurations
            .map((e) => int.tryParse(e.toString()))
            .whereType<int>()
            .toList();
        if (parsed.isNotEmpty) {
          _durationOptions = parsed;
          if (!_durationOptions.contains(_selectedMinutes)) {
            _selectedMinutes = _durationOptions.last;
          }
        }
      }
      if (rawSounds is List && rawSounds.isNotEmpty) {
        _ambientSounds = rawSounds.map((e) => e.toString()).toList();
      }
      if (rawMaterials is List && rawMaterials.isNotEmpty) {
        final list = rawMaterials.whereType<Map<String, dynamic>>().toList();
        if (list.isNotEmpty) {
          final preferred = list.firstWhere(
            (m) => (m['judul'] ?? '').toString().contains('Lepaskan Cemas'),
            orElse: () => list.first,
          );
          _primaryMaterialId = int.tryParse(
            (preferred['id_materi'] ?? preferred['id'] ?? '').toString(),
          );
          final title = (preferred['title'] ?? preferred['judul'] ?? '').toString().trim();
          if (title.isNotEmpty) {
            _sessionTitle = title;
          }
        }
      }
    });
  }

  void _startMeditationSession() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MeditationSessionPage(
          durationMinutes: _selectedMinutes,
          tickDuration: widget.sessionTickDuration,
          overrideTotalSeconds: widget.overrideSessionSeconds,
          materialId: _primaryMaterialId,
          sessionTitle: _sessionTitle,
          ambientSounds: _ambientSounds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RelaxationColors.heroGradientTop,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/Background_1.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        RelaxationColors.heroGradientTop,
                        RelaxationColors.heroGradientBottom,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(context)),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 12),
                      decoration: const BoxDecoration(
                        color: RelaxationColors.surfaceWhite,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeroCard(),
                          const SizedBox(height: 24),
                          const Text(
                            'Pojok Relaksasi Lainnya',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: RelaxationColors.navy,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildOtherCard(
                            imageAsset: 'assets/image/maskot musik.png',
                            fallbackEmoji: '🎵',
                            title: 'Musik Relaksasi',
                            description:
                                'Mendengarkan musik untuk menenangkan pikiran',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const MusicRelaxationPage(),
                              ),
                            ),
                          ),
                          _buildOtherCard(
                            imageAsset: 'assets/image/maskot pernapasan.png',
                            fallbackEmoji: '🌬️',
                            title: 'Pernapasan',
                            description: 'Mengatur fokus melalui pernapasan',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const BreathingPage(),
                              ),
                            ),
                          ),
                          _buildOtherCard(
                            imageAsset: 'assets/image/maskot cerita.png',
                            fallbackEmoji: '📖',
                            title: 'Ruang Cerita',
                            description: 'Menemukan makna melalui cerita',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StoryRoomPage(),
                              ),
                            ),
                          ),
                          _buildOtherCard(
                            imageAsset: 'assets/image/maskot baca.png',
                            fallbackEmoji: '📚',
                            title: 'Ruang Pustaka',
                            description: 'Temukan inspirasi dalam tulisan',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const StoryReadingPage(isStory: false),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RelaxationColors.surfaceWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: RelaxationColors.navy,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Meditasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: RelaxationColors.navy,
                ),
              ),
              Text(
                'POJOK RELAKSASI',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF476496),
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD6EEFF), Color(0xFFF3FAFF)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B256B),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meditasi',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: RelaxationColors.navy,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '5-10 menit untuk melepaskan beban dan cemas',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF475569),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 108,
                height: 108,
                child: Image.asset(
                  'assets/image/maskot 7.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.self_improvement_rounded,
                    size: 64,
                    color: RelaxationColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: _durationOptions.map((minutes) {
              final selected = _selectedMinutes == minutes;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMinutes = minutes),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFB5E3FF) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '$minutes mnt',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? RelaxationColors.navy
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _startMeditationSession,
            style: ElevatedButton.styleFrom(
              backgroundColor: _navyDeep,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text(
              'Mulai Sesi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherCard({
    required String imageAsset,
    required String fallbackEmoji,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: RelaxationColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RelaxationColors.cardBorder, width: 1),
          boxShadow: const [
            BoxShadow(
              color: RelaxationColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    fallbackEmoji,
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lanjutkan',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _navyDeep,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: _navyDeep,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
