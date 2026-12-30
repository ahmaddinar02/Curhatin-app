import 'package:flutter/material.dart';

import '../features/relaxation/pages/sub_pages/music_relaxation_page.dart';
import '../services/music_player_service.dart';

/// Membungkus seluruh aplikasi dan menampilkan mini-player di bagian bawah
/// setiap halaman selama ada lagu relaksasi yang aktif.
class GlobalMusicPlayer extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const GlobalMusicPlayer({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final player = MusicPlayerService.instance;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        // Halaman musik punya mini-player sendiri, dan saat keyboard terbuka
        // ruang layar diprioritaskan untuk mengetik.
        final visible = player.track != null &&
            !player.isMusicPageOpen &&
            MediaQuery.viewInsetsOf(context).bottom == 0;

        return Column(
          children: [
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: visible,
                child: child,
              ),
            ),
            if (visible) _buildBar(player),
          ],
        );
      },
    );
  }

  Widget _buildBar(MusicPlayerService player) {
    final track = player.track!;
    return Material(
      key: const Key('global_music_player'),
      color: const Color(0xFF00216B),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 10, 8),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  key: const Key('global_player_open'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => navigatorKey.currentState?.push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MusicRelaxationPage(),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        player.isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.music_note_rounded,
                        color: Colors.white,
                        size: 22,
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
                                fontSize: 13,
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
                                color: Color(0xFFB7C9EA),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const Key('global_player_play_pause'),
                onPressed: player.toggle,
                color: Colors.white,
                icon: Icon(
                  player.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
              ),
              IconButton(
                key: const Key('global_player_close'),
                onPressed: player.stop,
                color: const Color(0xFFB7C9EA),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
