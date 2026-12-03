import 'package:curhatin/features/relaxation/pages/sub_pages/breathing_complete_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/breathing_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'BreathingPage menampilkan hitungan mundur 01:00, 03:00, dan 05:00 sesuai durasi yang dipilih',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BreathingPage(),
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
      expectAsset('assets/image/maskot pernapasan.png');

      expect(find.text('Pernapasan'), findsOneWidget);
      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('PERNAPASAN'), findsOneWidget);
      expect(find.text('Tarik Napas'), findsOneWidget);
      expect(find.text('01:00'), findsOneWidget);

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('3 mnt'));
      await tester.pumpAndSettle();
      expect(find.text('03:00'), findsOneWidget);

      await tester.tap(find.text('5 mnt'));
      await tester.pumpAndSettle();
      expect(find.text('05:00'), findsOneWidget);

      await tester.tap(find.text('1 mnt'));
      await tester.pumpAndSettle();
      expect(find.text('01:00'), findsOneWidget);
    },
  );

  testWidgets(
    'Hitungan mundur berjalan hingga 00:00 lalu mengarahkan ke BreathingCompletePage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BreathingPage(
            tickDuration: Duration(milliseconds: 50),
            overrideTotalSeconds: 12,
          ),
        ),
      );

      expect(find.text('00:12'), findsOneWidget);

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Latihan'));
      await tester.pump();
      expect(find.text('Hentikan Latihan'), findsOneWidget);

      // Setelah beberapa tick, timer mundur berkurang
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.text('00:12'), findsNothing);

      // Tunggu sisa durasi sampai selesai (12 * 50ms = 600ms total)
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(BreathingCompletePage), findsOneWidget);
      expect(find.byType(BreathingPage), findsNothing);
      expect(find.text('Luar Biasa, Kamu Berhasil!'), findsOneWidget);
      expect(find.text('00:12'), findsOneWidget);
      expect(find.text('Menit Sesi'), findsOneWidget);
      expect(find.text('Siklus Napas'), findsOneWidget);
      expect(find.text('Beruntun 🔥'), findsOneWidget);
      expect(find.text('Ruang Cerita'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk kartu Ruang Cerita pada BreathingCompletePage tidak membuka halaman maupun notifikasi',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BreathingPage(
            tickDuration: Duration(milliseconds: 50),
            overrideTotalSeconds: 12,
          ),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Latihan'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ruang Cerita'));
      await tester.pumpAndSettle();

      expect(find.byType(BreathingCompletePage), findsOneWidget);
      expect(find.byType(StoryReadingPage), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );
}
