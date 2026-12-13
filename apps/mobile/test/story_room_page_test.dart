import 'package:curhatin/features/relaxation/pages/sub_pages/story_room_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'StoryRoomPage menampilkan Background_1, maskot cerita, daftar audio cerita, status aktif awal, dan mini-player',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryRoomPage(),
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
      expectAsset('assets/image/maskot cerita.png');

      expect(find.text('Ruang Cerita'), findsOneWidget);
      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('Semua Audio'), findsOneWidget);
      expect(find.text('• 6 mnt 53 dtk'), findsOneWidget);

      final miniPlayer = find.byKey(const Key('story_mini_player'));
      expect(miniPlayer, findsOneWidget);
      expect(
        find.descendant(
          of: miniPlayer,
          matching: find.text('Sampai sekarang belum lupa'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Rintik Sedu')),
        findsOneWidget,
      );

      expect(find.byIcon(Icons.graphic_eq_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.headphones_rounded), findsNWidgets(4));

      const expectedTitles = [
        'Sampai sekarang belum lupa',
        'Ga tau, bingung',
        'Mulai jarang',
        'Pulang ke Diri Sendiri',
        'Berdamai dengan Sepi',
      ];

      final storyList = find.byKey(const Key('story_audio_list'));
      for (final title in expectedTitles) {
        final itemFinder = find.descendant(
          of: storyList,
          matching: find.text(title),
        );
        await tester.ensureVisible(itemFinder);
        expect(itemFinder, findsOneWidget);
      }
    },
  );

  testWidgets(
    'Mengetuk cerita Mulai jarang memperbarui mini-player dan tombol pause/play melakukan sinkronisasi',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryRoomPage(),
        ),
      );

      final storyList = find.byKey(const Key('story_audio_list'));
      final targetStory = find.descendant(
        of: storyList,
        matching: find.text('Mulai jarang'),
      );
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(targetStory);
      await tester.pumpAndSettle();
      await tester.tap(targetStory);
      await tester.pump();

      final miniPlayer = find.byKey(const Key('story_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Mulai jarang')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
      expect(find.byType(SnackBar), findsNothing);

      await tester.tap(find.byKey(const Key('story_mini_player_play_pause')));
      await tester.pump();

      expect(find.byIcon(Icons.pause_rounded), findsNothing);
      expect(find.byIcon(Icons.play_arrow_rounded), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('story_mini_player_play_pause')));
      await tester.pump();

      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
    },
  );

  testWidgets(
    'Mengetuk tombol opsi mini-player membuka bottom sheet dan memilih Putar Cerita Berikutnya berpindah ke Ga tau, bingung',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryRoomPage(),
        ),
      );

      await tester.tap(find.byKey(const Key('story_mini_player_more')));
      await tester.pumpAndSettle();

      expect(find.text('Putar Cerita Berikutnya'), findsOneWidget);
      expect(find.text('Jeda'), findsOneWidget);

      await tester.tap(find.text('Putar Cerita Berikutnya'));
      await tester.pumpAndSettle();

      final miniPlayer = find.byKey(const Key('story_mini_player'));
      expect(
        find.descendant(of: miniPlayer, matching: find.text('Ga tau, bingung')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.pause_rounded), findsNWidgets(2));
    },
  );
}
