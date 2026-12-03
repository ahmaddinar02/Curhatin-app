import 'package:curhatin/features/mood/data/mood_repository.dart';
import 'package:curhatin/features/mood/pages/mood_tracker_page.dart';
import 'package:curhatin/features/mood/widgets/mood_monthly_calendar_card.dart';
import 'package:curhatin/features/mood/widgets/mood_weekly_calendar_card.dart';
import 'package:curhatin/widgets/curhatin_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'MoodTrackerPage memakai Background_1.png dan mendukung filter 7 Hari & 30 Hari',
    (WidgetTester tester) async {
      final fixedNow = DateTime(2026, 10, 24);
      final repo = MoodRepository.forTest(referenceDate: fixedNow);

      await tester.pumpWidget(
        MaterialApp(
          home: MoodTrackerPage(
            repository: repo,
            initialDate: fixedNow,
          ),
        ),
      );

      // Pastikan memakai Background_1.png
      final bgFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/Background_1.png',
      );
      expect(bgFinder, findsOneWidget);

      // Default mode 7 Hari (mingguan)
      expect(find.text('Aktivitas Mingguan'), findsOneWidget);
      expect(find.byType(MoodWeeklyCalendarCard), findsOneWidget);
      expect(find.byType(MoodMonthlyCalendarCard), findsNothing);
      expect(find.text('19 – 25 Okt 2026'), findsOneWidget);

      // Pindah ke filter 30 Hari (bulanan)
      await tester.tap(find.text('30 Hari'));
      await tester.pumpAndSettle();

      expect(find.text('Aktivitas Bulanan'), findsOneWidget);
      expect(find.byType(MoodMonthlyCalendarCard), findsOneWidget);
      expect(find.byType(MoodWeeklyCalendarCard), findsNothing);
      expect(find.text('Oktober 2026'), findsOneWidget);
    },
  );

  testWidgets(
    'Pengguna dapat mencatat mood harian dan langsung memperbarui statistik',
    (WidgetTester tester) async {
      final fixedNow = DateTime(2026, 10, 24);
      final repo = MoodRepository.forTest(referenceDate: fixedNow);
      final weekDates = repo.daysInWeek(fixedNow);
      final beforeCount = repo.calculateStats(weekDates).loggedDays;

      await tester.pumpWidget(
        MaterialApp(
          home: MoodTrackerPage(
            repository: repo,
            initialDate: fixedNow,
          ),
        ),
      );

      expect(find.text('$beforeCount Hari Tercatat'), findsOneWidget);
      expect(find.text('Catat Mood Hari Ini'), findsOneWidget);

      // Catat mood hari ini
      await tester.tap(find.text('Catat Mood Hari Ini'));
      await tester.pumpAndSettle();

      expect(find.text('Catat Mood Harian'), findsOneWidget);
      await tester.tap(find.text('Sangat Baik'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField),
        'Hari ini terasa jauh lebih damai.',
      );
      await tester.tap(find.text('Simpan Mood'));
      await tester.pumpAndSettle();

      final afterCount = repo.calculateStats(weekDates).loggedDays;
      expect(afterCount, equals(beforeCount + 1));
      expect(find.text('$afterCount Hari Tercatat'), findsOneWidget);
      expect(find.text('Ubah Mood Hari Ini'), findsOneWidget);
    },
  );

  testWidgets(
    'Navigasi periode minggu dan bulan bergeser dengan benar',
    (WidgetTester tester) async {
      final fixedNow = DateTime(2026, 10, 24);
      final repo = MoodRepository.forTest(referenceDate: fixedNow);

      await tester.pumpWidget(
        MaterialApp(
          home: MoodTrackerPage(
            repository: repo,
            initialDate: fixedNow,
          ),
        ),
      );

      expect(find.text('19 – 25 Okt 2026'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.text('12 – 18 Okt 2026'), findsOneWidget);

      await tester.tap(find.text('30 Hari'));
      await tester.pumpAndSettle();
      expect(find.text('Oktober 2026'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
    },
  );

  testWidgets(
    'MoodTrackerPage menampilkan footer dengan tab Aktivitas aktif',
    (WidgetTester tester) async {
      final fixedNow = DateTime(2026, 10, 24);
      final repo = MoodRepository.forTest(referenceDate: fixedNow);

      await tester.pumpWidget(
        MaterialApp(
          home: MoodTrackerPage(
            repository: repo,
            initialDate: fixedNow,
          ),
        ),
      );

      final bottomNavFinder = find.byType(CurhatinBottomNav);
      expect(bottomNavFinder, findsOneWidget);

      final bottomNav = tester.widget<CurhatinBottomNav>(bottomNavFinder);
      expect(bottomNav.activeIndex, equals(1));
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Aktivitas'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    },
  );
}
