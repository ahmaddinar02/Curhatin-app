import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:curhatin/features/journal/journal_page_screens.dart';
import 'package:curhatin/features/relaxation/data/dummy_relaxation_data.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/music_relaxation_page.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:curhatin/services/music_player_service.dart';
import 'package:curhatin/widgets/global_music_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAudioPlayer extends Fake implements AudioPlayer {
  final calls = <String>[];
  final completed = StreamController<void>.broadcast(sync: true);

  @override
  Stream<void> get onPlayerComplete => completed.stream;

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async =>
      calls.add('play');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> stop() async => calls.add('stop');
}

void main() {
  testWidgets(
    'Lagu tetap terputar saat pindah ke Jurnal, statusnya pulih saat kembali, dan berhenti saat logout',
    (WidgetTester tester) async {
      final audio = _FakeAudioPlayer();
      final service = MusicPlayerService.instance;
      service.playerFactory = () => audio;

      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          builder: (_, child) =>
              GlobalMusicPlayer(navigatorKey: navigator, child: child!),
          home: const SizedBox(),
        ),
      );
      Future<void> open(Widget page) async {
        navigator.currentState!
            .push(MaterialPageRoute<void>(builder: (_) => page));
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        navigator.currentState!.pop();
        await tester.pumpAndSettle();
      }

      Finder inMiniPlayer(Finder matching) => find.descendant(
            of: find.byKey(const Key('music_mini_player')),
            matching: matching,
          );

      final globalBar = find.byKey(const Key('global_music_player'));
      expect(globalBar, findsNothing);

      await open(const MusicRelaxationPage());
      final song = find.text('Hati-Hati di Jalan');
      await tester.ensureVisible(song);
      await tester.pumpAndSettle();
      await tester.tap(song);
      await tester.pumpAndSettle();
      expect(audio.calls, ['stop', 'play']);
      expect(globalBar, findsNothing);

      await back();
      expect(find.byType(MusicRelaxationPage), findsNothing);
      await open(const JournalPage());
      expect(service.isPlaying, isTrue);
      expect(audio.calls, ['stop', 'play']);

      // Mini-player tampil di Jurnal, bisa menjeda, dan membuka halaman musik
      expect(globalBar, findsOneWidget);
      final globalToggle = find.byKey(const Key('global_player_play_pause'));
      await tester.tap(globalToggle);
      await tester.pumpAndSettle();
      expect(service.isPlaying, isFalse);
      expect(globalBar, findsOneWidget);
      await tester.tap(globalToggle);
      await tester.pumpAndSettle();
      expect(audio.calls, ['stop', 'play', 'pause', 'resume']);
      audio.calls.clear();

      // Disembunyikan saat keyboard terbuka
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(globalBar, findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('global_player_open')));
      await tester.pumpAndSettle();
      expect(find.byType(MusicRelaxationPage), findsOneWidget);
      expect(globalBar, findsNothing);
      expect(inMiniPlayer(find.text('Hati-Hati di Jalan')), findsOneWidget);
      expect(inMiniPlayer(find.byIcon(Icons.pause_rounded)), findsOneWidget);

      final toggle = find.byKey(const Key('mini_player_play_pause'));
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(audio.calls, ['pause', 'resume']);

      audio.completed.add(null);
      await tester.pumpAndSettle();
      expect(
        inMiniPlayer(find.byIcon(Icons.play_arrow_rounded)),
        findsOneWidget,
      );

      // Lagu yang sudah selesai dapat diputar ulang dari mini-player global
      await back();
      await tester.tap(globalToggle);
      await tester.pumpAndSettle();
      expect(audio.calls.last, 'play');

      await tester.tap(find.byKey(const Key('global_player_close')));
      await tester.pumpAndSettle();
      expect(globalBar, findsNothing);
      expect(audio.calls.last, 'stop');

      await service.play(
        DummyRelaxationData.musicTracks.first,
        AssetSource('audio/hati_hati_di_jalan.mp3'),
        DummyRelaxationData.musicTracks,
      );
      await ApiService.logout();
      expect(audio.calls.last, 'stop');
      expect(service.track, isNull);
    },
  );
}
