import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'StoryReadingPage menampilkan Background_1, maskot baca, dropdown Semua, dan 5 artikel bacaan',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryReadingPage(isStory: false),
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
      expectAsset('assets/image/maskot baca.png');

      expect(find.text('Ruang Pustaka'), findsOneWidget);
      expect(find.text('POJOK RELAKSASI'), findsOneWidget);
      expect(find.text('Daftar Ruang Pustaka'), findsOneWidget);

      final dropdown = find.byKey(const Key('reading_filter_dropdown'));
      expect(dropdown, findsOneWidget);
      expect(
        find.descendant(of: dropdown, matching: find.text('Semua')),
        findsOneWidget,
      );

      const expectedTitles = [
        '5 Cara Sederhana Menjaga Kesehatan Mental',
        'Mindfulness: Hadir di Momen Ini',
        'Mengenal Batas Diri (Boundaries)',
        'Cara Tenang Menghadapi Overthinking',
        'Istirahat Bukan Berarti Malas',
      ];

      final articleList = find.byKey(const Key('reading_article_list'));
      for (final title in expectedTitles) {
        expect(
          find.descendant(of: articleList, matching: find.text(title)),
          findsOneWidget,
        );
      }

      expect(
        find.descendant(
            of: articleList, matching: find.text('Baca selengkapnya')),
        findsNWidgets(5),
      );
      expect(
        find.descendant(of: articleList, matching: find.text('5 mnt')),
        findsNothing,
      );
      expect(
        find.descendant(
            of: articleList, matching: find.byIcon(Icons.access_time_rounded)),
        findsNothing,
      );
      expect(find.byIcon(Icons.menu_book_rounded), findsNothing);
      expect(find.byIcon(Icons.auto_stories_rounded), findsNothing);
    },
  );

  testWidgets(
    'Filter dropdown Mindfulness memfilter artikel bacaan dan opsi Semua memulihkan daftar penuh',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryReadingPage(isStory: false),
        ),
      );

      final dropdown = find.byKey(const Key('reading_filter_dropdown'));
      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(dropdown);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('reading_filter_item_Mindfulness')));
      await tester.pumpAndSettle();

      final articleList = find.byKey(const Key('reading_article_list'));
      expect(
        find.descendant(
          of: articleList,
          matching: find.text('Mindfulness: Hadir di Momen Ini'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: articleList,
          matching: find.text('Cara Tenang Menghadapi Overthinking'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: articleList,
          matching: find.text('5 Cara Sederhana Menjaga Kesehatan Mental'),
        ),
        findsNothing,
      );

      await tester.ensureVisible(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reading_filter_item_Semua')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: articleList,
          matching: find.text('5 Cara Sederhana Menjaga Kesehatan Mental'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Mengetuk artikel membuka halaman detail tanpa durasi menit baca dan tanpa tombol Selesai Membaca serta dapat kembali dengan tombol back',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StoryReadingPage(isStory: false),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();

      final firstArticle =
          find.text('5 Cara Sederhana Menjaga Kesehatan Mental');
      await tester.tap(firstArticle);
      await tester.pumpAndSettle();

      final bgFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/Background_1.png',
      );
      expect(bgFinder, findsOneWidget);
      expect(find.text('1. Tidur yang Cukup'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      expect(find.byIcon(Icons.access_time_rounded), findsNothing);
      expect(find.textContaining('menit baca'), findsNothing);
      expect(find.text('Selesai Membaca'), findsNothing);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Ruang Pustaka'), findsOneWidget);
    },
  );
}
