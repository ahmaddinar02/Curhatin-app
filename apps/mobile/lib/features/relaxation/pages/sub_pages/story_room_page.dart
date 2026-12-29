import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../data/dummy_relaxation_data.dart';
import '../../models/relaxation_content_model.dart';
import '../../theme/relaxation_theme.dart';

/// Halaman Ruang Cerita (audio) dengan background langit, hero maskot cerita,
/// daftar kartu audio pada panel putih, dan mini-player tetap di bagian bawah.
class StoryRoomPage extends StatefulWidget {
  const StoryRoomPage({super.key});

  @override
  State<StoryRoomPage> createState() => _StoryRoomPageState();
}

class _StoryRoomPageState extends State<StoryRoomPage> {
  static const Color _navyDeep = Color(0xFF002677);
  static const Color _miniPlayerNavy = Color(0xFF00216B);

  List<RelaxationAudioStory> _stories = DummyRelaxationData.audioStories;
  int _selectedStoryIndex = 0;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _fetchStoriesFromBackend();
  }

  Future<void> _fetchStoriesFromBackend() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getRelaxationStories();
    if (!mounted || res['success'] != true) return;

    final rawList = res['data'];
    if (rawList is! List || rawList.isEmpty) return;

    final loaded = rawList
        .whereType<Map<String, dynamic>>()
        .map(RelaxationAudioStory.fromJson)
        .toList();
    if (loaded.isEmpty) return;

    setState(() {
      _stories = loaded;
      if (_selectedStoryIndex >= _stories.length) {
        _selectedStoryIndex = 0;
      }
      _isPlaying = false;
    });
  }

  void _recordStoryPlay(RelaxationAudioStory story) {
    final materiId = int.tryParse(story.id);
    if (materiId == null || !ApiService.isUserRole) return;
    ApiService.startRelaxationSession(
      materiId: materiId,
      fitur: 'cerita',
      durationSeconds: story.durationSeconds > 0 ? story.durationSeconds : 300,
      status: 'selesai',
    );
  }

  void _onSelectStory(int index) {
    setState(() {
      if (index == _selectedStoryIndex) {
        _isPlaying = !_isPlaying;
      } else {
        _selectedStoryIndex = index;
        _isPlaying = true;
      }
    });
    if (_isPlaying && index >= 0 && index < _stories.length) {
      _recordStoryPlay(_stories[index]);
    }
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _playNextStory() {
    setState(() {
      _selectedStoryIndex = (_selectedStoryIndex + 1) % _stories.length;
      _isPlaying = true;
    });
    _recordStoryPlay(_stories[_selectedStoryIndex]);
  }

  void _showStoryOptions(RelaxationAudioStory story, int index) {
    final isCurrentPlaying = index == _selectedStoryIndex && _isPlaying;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: RelaxationColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: RelaxationColors.handleBar,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  story.title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: RelaxationColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${story.author} • ${story.duration}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  story.description,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    isCurrentPlaying
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                    color: _navyDeep,
                  ),
                  title: Text(
                    isCurrentPlaying ? 'Jeda' : 'Putar',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _onSelectStory(index);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.skip_next_rounded,
                    color: _navyDeep,
                  ),
                  title: const Text(
                    'Putar Cerita Berikutnya',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _playNextStory();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF64748B),
                  ),
                  title: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentStory = _stories[_selectedStoryIndex];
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
                  SliverToBoxAdapter(child: _buildHeroMascot()),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: RelaxationColors.surfaceWhite,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x140B256B),
                            blurRadius: 18,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Semua Audio',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: RelaxationColors.navy,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Column(
                            key: const Key('story_audio_list'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: List.generate(
                              _stories.length,
                              (index) => _buildStoryCard(index, _stories[index]),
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
        bottomNavigationBar: _buildMiniPlayer(currentStory),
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
                'Ruang Cerita',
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

  Widget _buildHeroMascot() {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: Image.asset(
          'assets/image/maskot cerita.png',
          height: 170,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(
            height: 170,
            child: Center(
              child: Icon(
                Icons.mic_rounded,
                size: 72,
                color: RelaxationColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCard(int index, RelaxationAudioStory story) {
    final isSelected = index == _selectedStoryIndex;
    final isStoryPlaying = isSelected && _isPlaying;

    return GestureDetector(
      onTap: () => _onSelectStory(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFBDDCFF)
              : RelaxationColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF9AC9FA)
                : RelaxationColors.cardBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0x1C0B256B)
                  : RelaxationColors.cardShadow,
              blurRadius: isSelected ? 14 : 12,
              offset: Offset(0, isSelected ? 5 : 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : const Color(0xFFF0F4FC),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color(0x1F0B256B),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    isSelected && isStoryPlaying
                        ? Icons.graphic_eq_rounded
                        : Icons.headphones_rounded,
                    color: _navyDeep,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: RelaxationColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  story.author,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () => _onSelectStory(index),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFFF2F6FD),
                                shape: BoxShape.circle,
                                boxShadow: isSelected
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x140B256B),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(
                                isSelected
                                    ? (isStoryPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded)
                                    : Icons.play_arrow_outlined,
                                color: _navyDeep,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 1,
                        color: isSelected
                            ? const Color(0xFF8CA6C8)
                            : const Color(0xFF94A3B8),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              story.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10.5,
                fontWeight: FontWeight.w400,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  '• ${story.duration}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 14),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showStoryOptions(story, index),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 18,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPlayer(RelaxationAudioStory story) {
    return Container(
      key: const Key('story_mini_player'),
      color: _miniPlayerNavy,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isPlaying
                      ? Icons.graphic_eq_rounded
                      : Icons.headphones_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      story.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFFB7C9EA),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                key: const Key('story_mini_player_play_pause'),
                onTap: _togglePlayPause,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: _miniPlayerNavy,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                key: const Key('story_mini_player_more'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _showStoryOptions(story, _selectedStoryIndex),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.more_vert_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
