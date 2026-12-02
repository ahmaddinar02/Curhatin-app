import 'package:curhatin/features/relaxation/pages/sub_pages/breathing_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'BreathingPage menampilkan UI awal sesuai desain referensi',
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
      expect(find.text('00:04'), findsOneWidget);
      expect(find.text('Tarik'), findsOneWidget);
      expect(find.text('Tahan'), findsOneWidget);
      expect(find.text('Hembuskan'), findsOneWidget);
      expect(find.text('1 mnt'), findsOneWidget);
      expect(find.text('3 mnt'), findsOneWidget);
      expect(find.text('5 mnt'), findsOneWidget);
      expect(find.text('Mulai Latihan'), findsOneWidget);
    },
  );

  testWidgets(
    'Latihan pernapasan selesai menampilkan BreathingCompleteView sesuai desain',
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
      await tester.pump();
      expect(find.text('Hentikan Latihan'), findsOneWidget);

      // Tunggu 12 tick (12 * 50ms = 600ms) + buffer agar sesi selesai
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('Luar Biasa, Kamu Berhasil!'), findsOneWidget);
      expect(find.text('PIKIRAN TENANG, JIWA SEHAT'), findsOneWidget);
      expect(find.text('Menit Sesi'), findsOneWidget);
      expect(find.text('Siklus Napas'), findsOneWidget);
      expect(find.text('Beruntun 🔥'), findsOneWidget);
      expect(find.text('Pojok Relaksasi Lainnya'), findsOneWidget);
      expect(find.text('Ruang Cerita'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk kartu Ruang Cerita pada layar selesai membuka StoryReadingPage',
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

      expect(find.byType(StoryReadingPage), findsOneWidget);
    },
  );
}
