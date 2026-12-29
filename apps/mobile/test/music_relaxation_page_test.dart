import 'package:curhatin/features/relaxation/data/dummy_relaxation_data.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/music_relaxation_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'MusicRelaxationPage menampilkan Background_1, maskot musik, semua daftar lagu, status aktif Faint, dan mini-player',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      void expectAsset(String assetPath) {
        final finder = find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == assetPath,
        );
        expect(finder, findsOneWidget);
      }

      expectAsset('assets/image/Background_1.png');
      expectAsset('assets/image/maskot musik.png');

      expect(find.text('Musik Relaksasi'), findsOneWidget);
      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('Semua Audio'), findsOneWidget);
      final filterDropdown = find.byKey(const Key('genre_filter_dropdown'));
      expect(filterDropdown, findsOneWidget);
      expect(
        find.descendant(of: filterDropdown, matching: find.text('Semua')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: filterDropdown,
          matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('genre_filter_Semua')), findsNothing);
      expect(find.byKey(const Key('genre_filter_Semangat')), findsNothing);
      expect(find.byKey(const Key('genre_filter_Tenang')), findsNothing);
      expect(find.byKey(const Key('genre_filter_Pop')), findsNothing);

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(miniPlayer, findsOneWidget);
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Faint')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Linkin Park')),
        findsOneWidget,
      );

      // Status awal aktif pada lagu pertama (Faint): equalizer & pause muncul di kartu dan mini-player
      expect(find.byIcon(Icons.graphic_eq_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));

      const expectedTitles = [
        'Faint',
        'Numb',
        'New Divide',
        "What I've Done",
        'In the End',
        'So Far Away',
        'Crawling',
      ];

      for (final title in expectedTitles) {
        await tester.scrollUntilVisible(
          find.text(title).first,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(title), findsAtLeastNWidgets(1));
      }
    },
  );

  testWidgets(
    'Mengetuk lagu Numb mengganti lagu aktif pada mini-player dan tombol pause/play melakukan sinkronisasi',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Numb'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Numb'));
      await tester.pump();

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Numb')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
      expect(find.byType(SnackBar), findsNothing);

      await tester.tap(find.byKey(const Key('mini_player_play_pause')));
      await tester.pump();

      expect(find.byIcon(Icons.pause_rounded), findsNothing);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('mini_player_play_pause')));
      await tester.pump();

      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
    },
  );

  testWidgets(
    'Mengetuk tombol opsi mini-player membuka bottom sheet dan memilih Putar Lagu Berikutnya berpindah ke Numb',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      await tester.tap(find.byKey(const Key('mini_player_more')));
      await tester.pumpAndSettle();

      expect(find.text('Putar Lagu Berikutnya'), findsOneWidget);
      expect(find.text('Jeda'), findsOneWidget);

      await tester.tap(find.text('Putar Lagu Berikutnya'));
      await tester.pumpAndSettle();

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Numb')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
    },
  );

  testWidgets(
    'Filter Tenang dari dropdown hanya menampilkan lagu bergenre Tenang dan memperbarui mini-player saat diputar',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      final dropdown = find.byKey(const Key('genre_filter_dropdown'));
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('genre_filter_item_Semua')), findsOneWidget);
      expect(
        find.byKey(const Key('genre_filter_item_Semangat')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('genre_filter_item_Tenang')), findsOneWidget);
      expect(find.byKey(const Key('genre_filter_item_Pop')), findsOneWidget);

      await tester.tap(find.byKey(const Key('genre_filter_item_Tenang')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: dropdown, matching: find.text('Tenang')),
        findsOneWidget,
      );

      final trackList = find.byKey(const Key('music_track_list'));
      expect(
        find.descendant(
            of: trackList, matching: find.text('Hujan di Jendela')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Senja yang Teduh')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Ombak Malam')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Angin Pagi')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Faint')),
        findsNothing,
      );
      expect(
        find.descendant(
            of: trackList, matching: find.text('Hati-Hati di Jalan')),
        findsNothing,
      );

      final hujanCard = find.descendant(
        of: trackList,
        matching: find.text('Hujan di Jendela'),
      );
      await tester.ensureVisible(hujanCard);
      await tester.tap(hujanCard);
      await tester.pump();

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(
        find.descendant(
            of: miniPlayer, matching: find.text('Hujan di Jendela')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Alunan Alam')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Filter Pop dari dropdown menampilkan lagu Pop, memperbarui mini-player ke Fix You, dan filter Semua memulihkan daftar penuh',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      final dropdown = find.byKey(const Key('genre_filter_dropdown'));
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('genre_filter_item_Pop')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: dropdown, matching: find.text('Pop')),
        findsOneWidget,
      );

      final trackList = find.byKey(const Key('music_track_list'));
      expect(
        find.descendant(
            of: trackList, matching: find.text('Hati-Hati di Jalan')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Monokrom')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Fix You')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Yellow')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: trackList, matching: find.text('Numb')),
        findsNothing,
      );
      expect(
        find.descendant(
            of: trackList, matching: find.text('Hujan di Jendela')),
        findsNothing,
      );

      final fixYouCard = find.descendant(
        of: trackList,
        matching: find.text('Fix You'),
      );
      await tester.ensureVisible(fixYouCard);
      await tester.tap(fixYouCard);
      await tester.pump();

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Fix You')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Coldplay')),
        findsOneWidget,
      );

      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('genre_filter_item_Semua')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: trackList, matching: find.text('Faint')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Lagu Hati-Hati di Jalan memiliki file audio MP3 dan dapat diputar dari MusicRelaxationPage',
    (WidgetTester tester) async {
      final hatiHati = DummyRelaxationData.musicTracks.firstWhere(
        (t) => t.title == 'Hati-Hati di Jalan',
      );
      expect(
        hatiHati.fileAudio,
        'assets/audio/hati_hati_di_jalan.mp3',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: MusicRelaxationPage(),
        ),
      );

      final trackCard = find.text('Hati-Hati di Jalan');
      await tester.ensureVisible(trackCard);
      await tester.pumpAndSettle();
      expect(find.text('Audio MP3'), findsOneWidget);

      await tester.tap(trackCard);
      await tester.pump();

      final miniPlayer = find.byKey(const Key('music_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Hati-Hati di Jalan')),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    },
  );
}
