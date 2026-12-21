import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../models/relaxation_content_model.dart';
import '../../theme/relaxation_theme.dart';
import 'breathing_complete_page.dart';

enum _BreathPhase { idle, inhale, hold, exhale }

/// Halaman latihan pernapasan Pojok Relaksasi dengan timer mundur 1, 3, atau 5 menit.
class BreathingPage extends StatefulWidget {
  final Duration tickDuration;
  final int? overrideTotalSeconds;

  const BreathingPage({
    super.key,
    this.tickDuration = const Duration(seconds: 1),
    this.overrideTotalSeconds,
  });

  @override
  State<BreathingPage> createState() => _BreathingPageState();
}

class _BreathingPageState extends State<BreathingPage>
    with SingleTickerProviderStateMixin {
  int _inhaleSeconds = 4;
  int _holdSeconds = 4;
  int _exhaleSeconds = 4;
  List<int> _durationOptions = const [1, 3, 5];
  static const Color _navyDeep = Color(0xFF002677);

  int _selectedMinutes = 1;
  bool _useOverrideSeconds = false;
  _BreathPhase _phase = _BreathPhase.idle;
  bool _isRunning = false;
  int _phaseSecondsLeft = 4;
  int _sessionSecondsRemaining = 60;
  int _elapsedSeconds = 0;
  int _completedCycles = 0;
  int _streakDays = 4;
  int? _materialId;
  String? _activeUsageSessionId;

  Timer? _timer;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  int get _configuredTotalSeconds => _useOverrideSeconds
      ? widget.overrideTotalSeconds!
      : (_selectedMinutes * 60);

  @override
  void initState() {
    super.initState();
    _useOverrideSeconds = widget.overrideTotalSeconds != null;
    _sessionSecondsRemaining = _configuredTotalSeconds;
    _animController = AnimationController(
      vsync: this,
      duration: widget.tickDuration * _inhaleSeconds,
    );
    _scaleAnim = Tween<double>(begin: 0.90, end: 1.08).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _fetchBreathingData();
  }

  Future<void> _fetchBreathingData() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getRelaxationBreathing();
    if (!mounted || res['success'] != true) return;

    setState(() {
      final serverStreak = int.tryParse((res['streak'] ?? '').toString());
      if (serverStreak != null && serverStreak > 0) {
        _streakDays = serverStreak;
      }

      final rawDurations = res['duration_options'];
      if (rawDurations is List && rawDurations.isNotEmpty) {
        final parsed = rawDurations
            .map((e) => int.tryParse(e.toString()))
            .whereType<int>()
            .toList();
        if (parsed.isNotEmpty) {
          _durationOptions = parsed;
        }
      }

      final rawExercises = res['data'];
      if (rawExercises is List && rawExercises.isNotEmpty) {
        final firstMap = rawExercises.whereType<Map<String, dynamic>>().firstOrNull;
        if (firstMap != null) {
          final ex = BreathingExercise.fromJson(firstMap);
          _materialId = int.tryParse(ex.id);
          if (!_isRunning) {
            _inhaleSeconds = ex.inhaleSeconds;
            _holdSeconds = ex.holdSeconds;
            _exhaleSeconds = ex.exhaleSeconds;
            _phaseSecondsLeft = _inhaleSeconds;
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    if (_isRunning && _activeUsageSessionId != null && ApiService.isUserRole) {
      ApiService.updateRelaxationSession(
        _activeUsageSessionId!,
        durationSeconds: _elapsedSeconds,
        status: 'dibatalkan',
      );
    }
    super.dispose();
  }

  String _formatSessionTime(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _startSession() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _phase = _BreathPhase.inhale;
      _phaseSecondsLeft = _inhaleSeconds;
      _sessionSecondsRemaining = _configuredTotalSeconds;
      _elapsedSeconds = 0;
      _completedCycles = 0;
    });

    _animController.duration = widget.tickDuration * _inhaleSeconds;
    _animController.forward(from: 0);

    _startBackendSession();

    _timer = Timer.periodic(widget.tickDuration, (_) {
      if (!mounted) return;
      _onTick();
    });
  }

  Future<void> _startBackendSession() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.startRelaxationSession(
      materiId: _materialId,
      fitur: 'pernapasan',
    );
    if (!mounted || res['success'] != true) return;
    final data = res['data'];
    if (data is Map<String, dynamic>) {
      _activeUsageSessionId = data['id']?.toString();
    }
  }

  void _onTick() {
    final nextElapsed = _elapsedSeconds + 1;
    final nextRemaining = _sessionSecondsRemaining - 1;
    final nextPhaseLeft = _phaseSecondsLeft - 1;
    var nextCycles = _completedCycles;

    if (nextPhaseLeft <= 0 && _phase == _BreathPhase.exhale) {
      nextCycles++;
    }

    if (nextRemaining <= 0) {
      _completeSession(nextElapsed, nextCycles);
      return;
    }

    setState(() {
      _elapsedSeconds = nextElapsed;
      _sessionSecondsRemaining = nextRemaining;
      _phaseSecondsLeft = nextPhaseLeft;
      _completedCycles = nextCycles;
      if (_phaseSecondsLeft <= 0) {
        _advancePhase();
      }
    });
  }

  void _advancePhase() {
    switch (_phase) {
      case _BreathPhase.idle:
      case _BreathPhase.exhale:
        _phase = _BreathPhase.inhale;
        _phaseSecondsLeft = _inhaleSeconds;
        _animController.duration = widget.tickDuration * _inhaleSeconds;
        _animController.forward(from: 0);
        break;
      case _BreathPhase.inhale:
        _phase = _BreathPhase.hold;
        _phaseSecondsLeft = _holdSeconds;
        _animController.stop();
        break;
      case _BreathPhase.hold:
        _phase = _BreathPhase.exhale;
        _phaseSecondsLeft = _exhaleSeconds;
        _animController.duration = widget.tickDuration * _exhaleSeconds;
        _animController.reverse(from: 1);
        break;
    }
  }

  void _completeSession(int finalElapsed, int finalCycles) {
    _timer?.cancel();
    _animController.stop();
    final safeCycles = finalCycles == 0 ? 1 : finalCycles;
    final usageId = _activeUsageSessionId;
    _activeUsageSessionId = null;

    setState(() {
      _elapsedSeconds = finalElapsed;
      _sessionSecondsRemaining = 0;
      _phaseSecondsLeft = 0;
      _completedCycles = safeCycles;
      _isRunning = false;
    });

    if (ApiService.isUserRole) {
      if (usageId != null) {
        ApiService.updateRelaxationSession(
          usageId,
          durationSeconds: finalElapsed,
          status: 'selesai',
        );
      } else {
        ApiService.startRelaxationSession(
          materiId: _materialId,
          fitur: 'pernapasan',
          durationSeconds: finalElapsed,
          status: 'selesai',
        );
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BreathingCompletePage(
          elapsedSeconds: finalElapsed,
          completedCycles: safeCycles,
          streakDays: _streakDays,
        ),
      ),
    );
  }

  void _stopSession() {
    _timer?.cancel();
    _animController.stop();
    _animController.reset();
    final usageId = _activeUsageSessionId;
    final elapsed = _elapsedSeconds;
    _activeUsageSessionId = null;
    if (usageId != null && ApiService.isUserRole) {
      ApiService.updateRelaxationSession(
        usageId,
        durationSeconds: elapsed,
        status: 'dibatalkan',
      );
    }
    setState(() {
      _isRunning = false;
      _phase = _BreathPhase.idle;
      _phaseSecondsLeft = _inhaleSeconds;
      _sessionSecondsRemaining = _configuredTotalSeconds;
    });
  }

  void _selectDuration(int minutes) {
    if (_isRunning) {
      _stopSession();
    }
    setState(() {
      _useOverrideSeconds = false;
      _selectedMinutes = minutes;
      _sessionSecondsRemaining = minutes * 60;
    });
  }

  String get _phaseLabel {
    switch (_phase) {
      case _BreathPhase.idle:
      case _BreathPhase.inhale:
        return 'Tarik Napas';
      case _BreathPhase.hold:
        return 'Tahan';
      case _BreathPhase.exhale:
        return 'Hembuskan';
    }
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
                      child: _buildExerciseBody(),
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
                'Pernapasan',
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

  Widget _buildExerciseBody() {
    final formattedSessionTime = _formatSessionTime(_sessionSecondsRemaining);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildHeaderBanner(),
          const SizedBox(height: 24),
          _buildBreathingCircle(formattedSessionTime),
          const SizedBox(height: 22),
          _buildPhaseIndicatorPill(),
          const SizedBox(height: 18),
          _buildDurationChips(),
          const SizedBox(height: 24),
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD9F0FF), Color(0xFFF3FAFF)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PERNAPASAN',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: RelaxationColors.navy,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Mengatur fokus melalui pernapasan',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 78,
            height: 78,
            child: Image.asset(
              'assets/image/maskot pernapasan.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.self_improvement_rounded,
                size: 46,
                color: RelaxationColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreathingCircle(String formattedSessionTime) {
    return SizedBox(
      width: 248,
      height: 248,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: 224,
              height: 224,
              decoration: const BoxDecoration(
                color: Color(0xFFE7F5FF),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 184,
                  height: 184,
                  decoration: const BoxDecoration(
                    color: Color(0xFFCBE9FF),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 144,
            height: 144,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x140B256B),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _phaseLabel,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: RelaxationColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formattedSessionTime,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: _navyDeep,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseIndicatorPill() {
    final isInhale =
        _phase == _BreathPhase.idle || _phase == _BreathPhase.inhale;
    final isHold = _phase == _BreathPhase.hold;
    final isExhale = _phase == _BreathPhase.exhale;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _phaseLabelItem('Tarik', isInhale),
          _phaseDot(),
          _phaseLabelItem('Tahan', isHold),
          _phaseDot(),
          _phaseLabelItem('Hembuskan', isExhale),
        ],
      ),
    );
  }

  Widget _phaseLabelItem(String label, bool active) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? RelaxationColors.navy : const Color(0xFF64748B),
      ),
    );
  }

  Widget _phaseDot() {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFCBD5E1),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildDurationChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _durationOptions.map((minutes) {
        final selected = _selectedMinutes == minutes;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: GestureDetector(
            onTap: () => _selectDuration(minutes),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFB5E3FF)
                    : const Color(0xFFF3F5F9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                '$minutes mnt',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      selected ? RelaxationColors.navy : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _isRunning ? _stopSession : _startSession,
        style: ElevatedButton.styleFrom(
          backgroundColor: _navyDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        icon: Icon(
          _isRunning ? Icons.stop_rounded : Icons.play_arrow_outlined,
          size: 20,
        ),
        label: Text(
          _isRunning ? 'Hentikan Latihan' : 'Mulai Latihan',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
