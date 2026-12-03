import 'package:curhatin/features/journal/journal_write_screens.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_complete_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_session_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'MeditationPage menampilkan UI awal, pilihan 3/5/10 mnt, dan menu lainnya sesuai desain',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MeditationPage(),
        ),
      );

      final bgFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/Background_1.png',
      );
      expect(bgFinder, findsOneWidget);

      final mascot7Finder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/maskot 7.png',
      );
      expect(mascot7Finder, findsOneWidget);

      expect(find.text('Meditasi'), findsNWidgets(2));
      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('3 mnt'), findsOneWidget);
      expect(find.text('5 mnt'), findsOneWidget);
      expect(find.text('10 mnt'), findsOneWidget);
      expect(find.text('Mulai Sesi'), findsOneWidget);
      expect(find.text('Pojok Relaksasi Lainnya'), findsOneWidget);
      expect(find.text('Musik Relaksasi'), findsOneWidget);
      expect(find.text('Pernapasan'), findsOneWidget);
      expect(find.text('Ruang Cerita'), findsOneWidget);
      expect(find.text('Ruang Baca'), findsOneWidget);

      // Pastikan Ruang Cerita tetap nonaktif tanpa notifikasi
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ruang Cerita'));
      await tester.pumpAndSettle();

      expect(find.byType(MeditationPage), findsOneWidget);
      expect(find.byType(StoryReadingPage), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'Memilih durasi 3 mnt lalu Mulai Sesi membuka MeditationSessionPage dengan timer 03:00',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MeditationPage(),
        ),
      );

      await tester.tap(find.text('3 mnt'));
      await tester.pump();
      await tester.tap(find.text('Mulai Sesi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(MeditationSessionPage), findsOneWidget);
      expect(find.text('03:00'), findsOneWidget);
      expect(find.text('SEDANG BERLANGSUNG'), findsOneWidget);
      expect(find.text('Sesi Meditasi Terpandu'), findsOneWidget);
      expect(find.text('Lepaskan Cemas & Stres'), findsOneWidget);
      expect(find.text('Suara Alam'), findsOneWidget);
      expect(find.text('Hujan Tenang'), findsOneWidget);
      expect(find.text('Angin Hutan'), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
      expect(find.byIcon(Icons.volume_off_rounded), findsNothing);
      expect(find.textContaining('Suara Dijeda'), findsNothing);
      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Alur Meditasi dari fase berlangsung hingga selesai mengarahkan ke MeditationCompletePage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MeditationPage(
            sessionTickDuration: Duration(milliseconds: 50),
            overrideSessionSeconds: 10,
          ),
        ),
      );

      await tester.tap(find.text('3 mnt'));
      await tester.pump();
      await tester.tap(find.text('Mulai Sesi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(MeditationSessionPage), findsOneWidget);

      // Tunggu sisa tick hingga selesai (10 * 50ms = 500ms total)
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.byType(MeditationCompletePage), findsOneWidget);
      expect(find.byType(MeditationSessionPage), findsNothing);
      expect(find.text('Napas Lega, Pikiran Tenang'), findsOneWidget);
      expect(find.text('PIKIRAN TENANG, JIWA SEHAT'), findsOneWidget);
      expect(find.text('Tulis Jurnal Refleksi'), findsOneWidget);
      expect(find.text('Musik Relaksasi'), findsOneWidget);
      expect(find.text('Selesai dan Kembali'), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk Tulis Jurnal Refleksi pada MeditationCompletePage membuka JournalWritePage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MeditationCompletePage(durationMinutes: 5),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tulis Jurnal Refleksi'));
      await tester.pumpAndSettle();

      expect(find.byType(JournalWritePage), findsOneWidget);
    },
  );
}
