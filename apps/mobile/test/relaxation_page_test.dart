import 'package:curhatin/features/relaxation/pages/relaxation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/music_relaxation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_room_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'RelaxationPage memakai Background_1, hero maskot 10, dan 5 kartu menu beserta maskotnya',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RelaxationPage(),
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
      expectAsset('assets/image/maskot 10.png');
      expectAsset('assets/image/maskot 7.png');
      expectAsset('assets/image/maskot musik.png');
      expectAsset('assets/image/maskot pernapasan.png');
      expectAsset('assets/image/maskot cerita.png');
      expectAsset('assets/image/maskot baca.png');

      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('Meditasi'), findsOneWidget);
      expect(find.text('Musik Relaksasi'), findsOneWidget);
      expect(find.text('Pernapasan'), findsOneWidget);
      expect(find.text('Ruang Cerita'), findsOneWidget);
      expect(find.text('Ruang Pustaka'), findsOneWidget);
      expect(find.text('Mulai'), findsNWidgets(5));
    },
  );

  testWidgets(
    'Mengetuk kartu Meditasi membuka MeditationPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RelaxationPage(),
        ),
      );

      await tester.tap(find.text('Meditasi'));
      await tester.pumpAndSettle();

      expect(find.byType(MeditationPage), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk kartu Ruang Cerita pada RelaxationPage membuka StoryRoomPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RelaxationPage(),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ruang Cerita'));
      await tester.pumpAndSettle();

      expect(find.byType(StoryRoomPage), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk kartu Musik Relaksasi membuka MusicRelaxationPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RelaxationPage(),
        ),
      );

      await tester.tap(find.text('Musik Relaksasi'));
      await tester.pumpAndSettle();

      expect(find.byType(MusicRelaxationPage), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk kartu Ruang Pustaka membuka StoryReadingPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: RelaxationPage(),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ruang Pustaka'));
      await tester.pumpAndSettle();

      expect(find.byType(StoryReadingPage), findsOneWidget);
    },
  );
}
