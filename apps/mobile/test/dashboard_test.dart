import 'package:curhatin/features/chatbot/pages/chatbot_page.dart';
import 'package:curhatin/features/mood/pages/mood_tracker_page.dart';
import 'package:curhatin/features/relaxation/pages/relaxation_page.dart';
import 'package:curhatin/screens/dashboard.dart';
import 'package:curhatin/widgets/curhatin_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Dashboard memakai Background_2, maskot 8 & 9, serta menghapus elemen kotak kuning',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      Image? findAssetImage(String assetPath) {
        final finder = find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == assetPath,
        );
        expect(finder, findsOneWidget);
        return tester.widget<Image>(finder);
      }

      findAssetImage('assets/image/Background_2.png');
      findAssetImage('assets/image/maskot 8.png');
      findAssetImage('assets/image/maskot 9.png');

      // Tidak ada lagi teks Kalender, Ahmad dani, atau Post Anonim
      expect(find.text('Kalender'), findsNothing);
      expect(find.text('Selengkapnya'), findsOneWidget);
      expect(find.text('Ahmad dani'), findsNothing);
      expect(find.text('Post Anonim'), findsNothing);
      expect(find.text('Buat Postingan'), findsOneWidget);
    },
  );

  testWidgets(
    'Klik Pojok Relaksasi pada Dashboard default membuka RelaxationPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      await tester.tap(find.text('Pojok Relaksasi'));
      await tester.pumpAndSettle();

      expect(find.byType(RelaxationPage), findsOneWidget);
    },
  );

  testWidgets(
    'Semua emote mood sejajar lurus',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      final moodIcons = <IconData>[
        Icons.sentiment_very_dissatisfied_rounded,
        Icons.sentiment_dissatisfied_rounded,
        Icons.sentiment_neutral_rounded,
        Icons.sentiment_satisfied_rounded,
        Icons.sentiment_very_satisfied_rounded,
      ];

      final firstDy = tester.getCenter(find.byIcon(moodIcons.first)).dy;
      for (final icon in moodIcons) {
        expect(tester.getCenter(find.byIcon(icon)).dy, equals(firstDy));
      }

      await tester.tap(find.byIcon(Icons.sentiment_very_dissatisfied_rounded));
      await tester.pumpAndSettle();

      final selectedDy = tester.getCenter(find.byIcon(moodIcons.first)).dy;
      for (final icon in moodIcons) {
        expect(tester.getCenter(find.byIcon(icon)).dy, equals(selectedDy));
      }
    },
  );

  testWidgets(
    'Klik Ngobrol dengan Athena membuka ChatbotPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ngobrol dengan Athena...'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatbotPage), findsOneWidget);
    },
  );

  testWidgets(
    'Klik Selengkapnya pada kartu mood membuka MoodTrackerPage dengan footer',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      await tester.tap(find.text('Selengkapnya'));
      await tester.pumpAndSettle();

      expect(find.byType(MoodTrackerPage), findsOneWidget);
      final moodNav = tester.widget<CurhatinBottomNav>(
        find.byType(CurhatinBottomNav),
      );
      expect(moodNav.activeIndex, equals(1));
    },
  );

  testWidgets(
    'Footer tetap dipertahankan di Dashboard dan MoodTrackerPage serta navigasi bolak-balik berfungsi',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      expect(
        tester
            .widget<CurhatinBottomNav>(find.byType(CurhatinBottomNav))
            .activeIndex,
        equals(0),
      );

      await tester.tap(find.text('Aktivitas'));
      await tester.pumpAndSettle();

      expect(find.byType(MoodTrackerPage), findsOneWidget);
      expect(
        tester
            .widget<CurhatinBottomNav>(find.byType(CurhatinBottomNav))
            .activeIndex,
        equals(1),
      );

      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();

      expect(find.byType(DashboardPage), findsOneWidget);
      expect(find.byType(MoodTrackerPage), findsNothing);
      expect(
        tester
            .widget<CurhatinBottomNav>(find.byType(CurhatinBottomNav))
            .activeIndex,
        equals(0),
      );
    },
  );
}
