import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../theme/relaxation_theme.dart';
import 'meditation_complete_page.dart';

/// Fase berlangsungnya sesi meditasi terpandu dengan iringan musik tenang/alam (Gambar 2).
class MeditationSessionPage extends StatefulWidget {
  final int durationMinutes;
  final Duration tickDuration;
  final int? overrideTotalSeconds;
  final int? materialId;
  final String sessionTitle;
  final List<String> ambientSounds;

  const MeditationSessionPage({
    super.key,
    this.durationMinutes = 10,
    this.tickDuration = const Duration(seconds: 1),
    this.overrideTotalSeconds,
    this.materialId,
    this.sessionTitle = 'Lepaskan Cemas & Stres',
    this.ambientSounds = const ['Suara Alam', 'Hujan Tenang', 'Angin Hutan'],
  });

  @override
  State<MeditationSessionPage> createState() => _MeditationSessionPageState();
}

class _MeditationSessionPageState extends State<MeditationSessionPage>
    with SingleTickerProviderStateMixin {
  static const Color _navyDeep = Color(0xFF002677);

  List<String> get _ambientSounds => widget.ambientSounds.isNotEmpty
      ? widget.ambientSounds
      : const ['Suara Alam', 'Hujan Tenang', 'Angin Hutan'];

  late final int _totalSeconds;
  int _elapsedSeconds = 0;
  bool _isPlaying = true;
  int _selectedSoundIndex = 0;
  String? _activeUsageSessionId;
  bool _didComplete = false;

  Timer? _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.overrideTotalSeconds ?? (widget.durationMinutes * 60);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startTimer();
    _startBackendUsageSession();
  }

  Future<void> _startBackendUsageSession() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.startRelaxationSession(
      materiId: widget.materialId,
      fitur: 'meditasi',
    );
    if (!mounted || res['success'] != true) return;
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      _activeUsageSessionId = data['id']?.toString();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    if (!_didComplete && _activeUsageSessionId != null && ApiService.isUserRole) {
      ApiService.updateRelaxationSession(
        _activeUsageSessionId!,
        durationSeconds: _elapsedSeconds,
        status: 'dibatalkan',
      );
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.tickDuration, (_) {
      if (!mounted || !_isPlaying) return;
      final nextElapsed = _elapsedSeconds + 1;
      if (nextElapsed >= _totalSeconds) {
        _completeSession(nextElapsed);
        return;
      }
      setState(() {
        _elapsedSeconds = nextElapsed;
      });
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    if (_isPlaying) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.stop();
    }
  }

  void _onSliderChanged(double value) {
    final nextElapsed = value.round().clamp(0, _totalSeconds);
    if (nextElapsed >= _totalSeconds) {
      _completeSession(_totalSeconds);
      return;
    }
    setState(() {
      _elapsedSeconds = nextElapsed;
    });
  }

  void _completeSession(int finalElapsed) {
    _didComplete = true;
    _timer?.cancel();
    _pulseController.stop();
    final safeElapsed = finalElapsed.clamp(0, _totalSeconds);
    setState(() {
      _elapsedSeconds = safeElapsed;
      _isPlaying = false;
    });

    if (ApiService.isUserRole) {
      if (_activeUsageSessionId != null) {
        ApiService.updateRelaxationSession(
          _activeUsageSessionId!,
          durationSeconds: safeElapsed,
          status: 'selesai',
        );
      } else {
        ApiService.startRelaxationSession(
          materiId: widget.materialId,
          fitur: 'meditasi',
          durationSeconds: safeElapsed,
          status: 'selesai',
        );
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MeditationCompletePage(
          durationMinutes: widget.durationMinutes,
        ),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final activeSoundText = _ambientSounds[_selectedSoundIndex];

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
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                _isPlaying ? 'SEDANG BERLANGSUNG' : 'DIJEDA',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Sesi Meditasi Terpandu',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: RelaxationColors.navy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          ScaleTransition(
                            scale: _pulseAnim,
                            child: Container(
                              width: 196,
                              height: 196,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD5EFFF),
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x160B256B),
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/image/maskot 7.png',
                                  width: 150,
                                  height: 150,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.self_improvement_rounded,
                                    size: 72,
                                    color: RelaxationColors.navy,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Column(
                            children: [
                              Text(
                                widget.sessionTitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: _navyDeep,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.record_voice_over_outlined,
                                    size: 15,
                                    color: Color(0xFF476496),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text.rich(
                                      TextSpan(
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 11.5,
                                          color: Color(0xFF64748B),
                                        ),
                                        children: [
                                          const TextSpan(text: 'Dipandu oleh '),
                                          const TextSpan(
                                            text: 'Athena',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: RelaxationColors.navy,
                                            ),
                                          ),
                                          TextSpan(text: ' • $activeSoundText'),
                                        ],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _buildAmbientSoundBar(),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Column(
                            children: [
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: _navyDeep,
                                  inactiveTrackColor: const Color(0xFFBFE6FF),
                                  thumbColor: _navyDeep,
                                  overlayColor:
                                      _navyDeep.withValues(alpha: 0.14),
                                  trackHeight: 5,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7,
                                  ),
                                ),
                                child: Slider(
                                  value: _elapsedSeconds
                                      .toDouble()
                                      .clamp(0, _totalSeconds.toDouble()),
                                  min: 0,
                                  max: _totalSeconds.toDouble(),
                                  onChanged: _onSliderChanged,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatTime(_elapsedSeconds),
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    Text(
                                      _formatTime(_totalSeconds),
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: const BoxDecoration(
                                color: _navyDeep,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x33002677),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 34,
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

  Widget _buildAmbientSoundBar() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        ...List.generate(_ambientSounds.length, (index) {
          final selected = _selectedSoundIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSoundIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFB5E3FF)
                    : const Color(0xFFF3F5F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _ambientSounds[index],
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      selected ? RelaxationColors.navy : const Color(0xFF475569),
                ),
              ),
            ),
          );
        }),
      ],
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
}
