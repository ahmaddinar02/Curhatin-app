import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

import '../features/relaxation/models/relaxation_content_model.dart';

/// Pemutar musik relaksasi tingkat aplikasi. Karena tidak dimiliki oleh satu
/// halaman, lagu tetap terputar saat pengguna berpindah ke fitur lain.
class MusicPlayerService extends ChangeNotifier {
  MusicPlayerService._();

  static final MusicPlayerService instance = MusicPlayerService._();

  /// Dapat diganti di unit/widget test.
  @visibleForTesting
  AudioPlayer Function() playerFactory = AudioPlayer.new;

  AudioPlayer? _player;
  RelaxationMusicTrack? _track;
  Source? _source;
  List<RelaxationMusicTrack> _queue = const [];
  bool _isPlaying = false;
  bool _isLoaded = false;
  int _request = 0;
  int _openMusicPages = 0;

  /// Lagu yang sedang diputar atau dijeda, null jika tidak ada.
  RelaxationMusicTrack? get track => _track;

  /// Daftar lagu tempat [track] dipilih.
  List<RelaxationMusicTrack> get queue => _queue;

  bool get isPlaying => _isPlaying;

  /// Apakah halaman Musik Relaksasi (yang punya mini-player sendiri) terbuka.
  bool get isMusicPageOpen => _openMusicPages > 0;

  void musicPageOpened() => _changeOpenPages(1);
  void musicPageClosed() => _changeOpenPages(-1);

  void _changeOpenPages(int delta) {
    _openMusicPages += delta;
    // Dipanggil dari initState/dispose, jadi tunda sampai frame selesai
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  /// Jeda lagu yang aktif, atau putar kembali.
  Future<void> toggle() async {
    final track = _track;
    final source = _source;
    if (track == null || source == null) return;
    await (_isPlaying ? pause() : play(track, source, _queue));
  }

  /// Putar [track], atau lanjutkan jika lagu yang sama sedang dijeda.
  Future<void> play(
    RelaxationMusicTrack track,
    Source source,
    List<RelaxationMusicTrack> queue,
  ) async {
    final canResume = _isLoaded && _track?.id == track.id;
    final request = ++_request;
    _track = track;
    _source = source;
    _queue = queue;
    _isPlaying = true;
    _isLoaded = canResume;
    notifyListeners();

    try {
      final player = _player ??= _createPlayer();
      if (canResume) {
        await player.resume();
      } else {
        await player.stop();
        if (request != _request) return;
        await player.play(source);
        if (request == _request) _isLoaded = true;
      }
      // Pengguna menjeda atau menghentikan lagu saat audio masih dimuat
      if (!_isPlaying) await player.pause();
    } catch (_) {
      if (request != _request) return;
      _isPlaying = false;
      _isLoaded = false;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    _request++;
    _isPlaying = false;
    notifyListeners();
    try {
      await _player?.pause();
    } catch (_) {}
  }

  Future<void> stop() async {
    if (_track == null) return;
    _request++;
    _track = null;
    _source = null;
    _queue = const [];
    _isPlaying = false;
    _isLoaded = false;
    notifyListeners();
    try {
      await _player?.stop();
    } catch (_) {}
  }

  /// Ganti daftar lagu (misalnya setelah dimuat dari backend) tanpa
  /// mengganggu lagu yang sedang diputar.
  void updateQueue(
    RelaxationMusicTrack track,
    List<RelaxationMusicTrack> queue,
  ) {
    _track = track;
    _queue = queue;
  }

  AudioPlayer _createPlayer() {
    final player = playerFactory();
    player.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _isLoaded = false;
      notifyListeners();
    });
    return player;
  }
}
