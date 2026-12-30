import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../services/api_service.dart';
import '../../../../services/music_player_service.dart';
import '../../data/dummy_relaxation_data.dart';
import '../../models/relaxation_content_model.dart';
import '../../theme/relaxation_theme.dart';

/// Halaman Musik Relaksasi dengan background langit, hero maskot musik,
/// daftar kartu audio pada panel putih, dan mini-player tetap di bagian bawah.
class MusicRelaxationPage extends StatefulWidget {
  const MusicRelaxationPage({super.key});

  @override
  State<MusicRelaxationPage> createState() => _MusicRelaxationPageState();
}

class _MusicRelaxationPageState extends State<MusicRelaxationPage> {
  static const Color _navyDeep = Color(0xFF002677);
  static const Color _miniPlayerNavy = Color(0xFF00216B);
  List<String> _genres = ['Semua', 'Semangat', 'Tenang', 'Pop'];

  List<RelaxationMusicTrack> _tracks = DummyRelaxationData.musicTracks;
  String _selectedGenre = 'Semua';
  int _selectedTrackIndex = 0;
  bool _isPlaying = true;
  final MusicPlayerService _player = MusicPlayerService.instance;

  @override
  void initState() {
    super.initState();
    // Lanjutkan tampilan lagu yang masih aktif dari kunjungan sebelumnya
    if (_player.track != null) {
      _tracks = _player.queue;
      _genres = _genresOf(_tracks);
      _syncFromPlayer();
    }
    _player.addListener(_onPlayerChanged);
    _player.musicPageOpened();
    _fetchMusicFromBackend();
  }

  @override
  void dispose() {
    // Pemutar sengaja tidak dihentikan agar lagu tetap terputar di halaman lain
    _player.removeListener(_onPlayerChanged);
    _player.musicPageClosed();
    super.dispose();
  }

  void _onPlayerChanged() {
    if (mounted) setState(_syncFromPlayer);
  }

  void _syncFromPlayer() {
    final active = _player.track;
    if (active == null) return;
    final index = _indexOfTrack(_tracks, active);
    if (index == -1) return;
    _selectedTrackIndex = index;
    _isPlaying = _player.isPlaying;
  }

  /// Cocokkan dengan id, lalu judul karena id data lokal dan backend berbeda.
  int _indexOfTrack(
    List<RelaxationMusicTrack> tracks,
    RelaxationMusicTrack track,
  ) {
    final index = tracks.indexWhere(
      (t) => t.id == track.id && t.title == track.title,
    );
    return index != -1
        ? index
        : tracks.indexWhere((t) => t.title == track.title);
  }

  List<String> _genresOf(List<RelaxationMusicTrack> tracks) => {
        'Semua',
        for (final track in tracks)
          if (track.category.isNotEmpty) track.category,
      }.toList();

  Future<void> _fetchMusicFromBackend() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getRelaxationMusic();
    if (!mounted || res['success'] != true) return;

    final rawList = res['data'];
    if (rawList is! List || rawList.isEmpty) return;

    final loaded = rawList
        .whereType<Map<String, dynamic>>()
        .map(RelaxationMusicTrack.fromJson)
        .toList();
    if (loaded.isEmpty) return;

    final active = _player.track;
    if (active != null) {
      final index = _indexOfTrack(loaded, active);
      // Pertahankan daftar lama jika lagu aktif tidak ada di daftar baru
      if (index == -1) return;
      _player.updateQueue(loaded[index], loaded);
    }

    setState(() {
      _tracks = loaded;
      _genres = _genresOf(loaded);
      if (!_genres.contains(_selectedGenre)) {
        _selectedGenre = 'Semua';
      }
      if (_selectedTrackIndex >= _tracks.length) {
        _selectedTrackIndex = 0;
      }
      _isPlaying = false;
      _syncFromPlayer();
    });
  }

  bool _hasExternalLink(RelaxationMusicTrack track) {
    final raw = track.fileAudio?.trim() ?? '';
    return raw.startsWith('http://') || raw.startsWith('https://');
  }

  bool _hasLocalAudio(RelaxationMusicTrack track) {
    final raw = track.fileAudio?.trim() ?? '';
    return raw.startsWith('assets/') || raw.startsWith('audio/');
  }

  String _backendOrigin() {
    final api = ApiService.baseUrl;
    return api.endsWith('/api') ? api.substring(0, api.length - 4) : api;
  }

  Future<void> _syncAudioPlayback(RelaxationMusicTrack track) async {
    final raw = track.fileAudio?.trim() ?? '';
    final isHttp = raw.startsWith('http://') || raw.startsWith('https://');
    final isYouTube = raw.contains('youtu.be/') || raw.contains('youtube.com/');

    if (isHttp && isYouTube) {
      if (_isPlaying) {
        await _player.stop();
        await _launchTrackUrlIfAny(track);
      }
      return;
    }

    if (!_isPlaying) {
      await _player.pause();
      return;
    }

    Source? source;
    if (raw.startsWith('assets/')) {
      source = AssetSource(raw.substring('assets/'.length));
    } else if (raw.startsWith('audio/')) {
      source = UrlSource('${_backendOrigin()}/$raw');
    } else if (isHttp) {
      source = UrlSource(raw);
    }

    if (source == null) {
      await _player.stop();
      return;
    }

    await _player.play(track, source, _tracks);
  }

  Future<void> _launchTrackUrlIfAny(RelaxationMusicTrack track) async {
    final raw = track.fileAudio?.trim() ?? '';
    if (!raw.startsWith('http://') && !raw.startsWith('https://')) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _recordTrackPlay(RelaxationMusicTrack track) {
    final materiId = int.tryParse(track.id);
    if (materiId == null || !ApiService.isUserRole) return;
    ApiService.startRelaxationSession(
      materiId: materiId,
      fitur: 'musik',
      durationSeconds: track.durationSeconds > 0 ? track.durationSeconds : 180,
      status: 'selesai',
    );
  }

  List<int> get _filteredTrackIndices {
    if (_selectedGenre == 'Semua') {
      return List<int>.generate(_tracks.length, (i) => i);
    }
    return [
      for (var i = 0; i < _tracks.length; i++)
        if (_tracks[i].category == _selectedGenre) i,
    ];
  }

  void _onSelectTrack(int index) {
    setState(() {
      if (index == _selectedTrackIndex) {
        _isPlaying = !_isPlaying;
      } else {
        _selectedTrackIndex = index;
        _isPlaying = true;
      }
    });
    if (index >= 0 && index < _tracks.length) {
      final track = _tracks[index];
      if (_isPlaying) {
        _recordTrackPlay(track);
      }
      _syncAudioPlayback(track);
    }
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    if (_selectedTrackIndex >= 0 && _selectedTrackIndex < _tracks.length) {
      _syncAudioPlayback(_tracks[_selectedTrackIndex]);
    }
  }

  void _playNextTrack() {
    final indices = _filteredTrackIndices;
    setState(() {
      if (indices.isEmpty) {
        _selectedTrackIndex = (_selectedTrackIndex + 1) % _tracks.length;
      } else {
        final pos = indices.indexOf(_selectedTrackIndex);
        if (pos == -1) {
          _selectedTrackIndex = indices.first;
        } else {
          _selectedTrackIndex = indices[(pos + 1) % indices.length];
        }
      }
      _isPlaying = true;
    });
    final track = _tracks[_selectedTrackIndex];
    _recordTrackPlay(track);
    _syncAudioPlayback(track);
  }

  void _showTrackOptions(RelaxationMusicTrack track, int index) {
    final isCurrentPlaying = index == _selectedTrackIndex && _isPlaying;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: RelaxationColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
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
                  track.title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: RelaxationColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      track.artist,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildCategoryChip(track.category),
                  ],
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
                    _onSelectTrack(index);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.skip_next_rounded,
                    color: _navyDeep,
                  ),
                  title: const Text(
                    'Putar Lagu Berikutnya',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _playNextTrack();
                  },
                ),
                if (_hasExternalLink(track))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.open_in_new_rounded,
                      color: _navyDeep,
                    ),
                    title: const Text(
                      'Putar di YouTube',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: RelaxationColors.textPrimary,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _launchTrackUrlIfAny(track);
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
        ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTrack = _tracks[_selectedTrackIndex];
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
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
                              _buildGenreFilterDropdown(),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Column(
                            key: const Key('music_track_list'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _filteredTrackIndices
                                .map(
                                  (masterIndex) => _buildTrackCard(
                                    masterIndex,
                                    _tracks[masterIndex],
                                  ),
                                )
                                .toList(),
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
        bottomNavigationBar: _buildMiniPlayer(currentTrack),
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
                'Musik Relaksasi',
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
          'assets/image/maskot musik.png',
          height: 170,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(
            height: 170,
            child: Center(
              child: Icon(
                Icons.headphones_rounded,
                size: 72,
                color: RelaxationColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackCard(int index, RelaxationMusicTrack track) {
    final isSelected = index == _selectedTrackIndex;
    final isTrackPlaying = isSelected && _isPlaying;

    return GestureDetector(
      onTap: () => _onSelectTrack(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFFF0F4FC),
                borderRadius: BorderRadius.circular(12),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: Color(0x180B256B),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isSelected && isTrackPlaying
                    ? Icons.graphic_eq_rounded
                    : Icons.music_note_rounded,
                color: _navyDeep,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCategoryChip(track.category),
                      if (_hasLocalAudio(track)) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9EEFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.audiotrack_rounded,
                                size: 11,
                                color: Color(0xFF1D62A8),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Audio MP3',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1D62A8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (_hasExternalLink(track)) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_circle_fill_rounded,
                                size: 11,
                                color: Color(0xFFBE123C),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'YouTube',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFBE123C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _onSelectTrack(index),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : const Color(0xFFF2F6FD),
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
                      ? (isTrackPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded)
                      : Icons.play_arrow_outlined,
                  color: _navyDeep,
                  size: 20,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showTrackOptions(track, index),
              child: const Padding(
                padding: EdgeInsets.only(left: 8, top: 6, bottom: 6, right: 2),
                child: Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreFilterDropdown() {
    return PopupMenuButton<String>(
      key: const Key('genre_filter_dropdown'),
      initialValue: _selectedGenre,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: RelaxationColors.surfaceWhite,
      elevation: 6,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: RelaxationColors.cardBorder),
      ),
      onSelected: (genre) => setState(() => _selectedGenre = genre),
      itemBuilder: (_) => _genres.map((genre) {
        final isSelected = genre == _selectedGenre;
        return PopupMenuItem<String>(
          key: Key('genre_filter_item_$genre'),
          value: genre,
          height: 42,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                genre,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isSelected ? _navyDeep : RelaxationColors.textPrimary,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 12),
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: _navyDeep,
                ),
              ],
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _navyDeep,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedGenre,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final Color backgroundColor;
    final Color textColor;
    switch (category) {
      case 'Tenang':
        backgroundColor = const Color(0xFFD6F5EC);
        textColor = const Color(0xFF0F766E);
        break;
      case 'Pop':
        backgroundColor = const Color(0xFFEDE9FF);
        textColor = const Color(0xFF5B21B6);
        break;
      default:
        backgroundColor = const Color(0xFFD9EEFF);
        textColor = const Color(0xFF1D62A8);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildMiniPlayer(RelaxationMusicTrack track) {
    return Container(
      key: const Key('music_mini_player'),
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
                      : Icons.music_note_rounded,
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
                      track.title,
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
                      track.artist,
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
                key: const Key('mini_player_play_pause'),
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
                key: const Key('mini_player_more'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _showTrackOptions(track, _selectedTrackIndex),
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
