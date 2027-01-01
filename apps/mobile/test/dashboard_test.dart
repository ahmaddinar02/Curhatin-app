import 'package:curhatin/core/app_settings.dart';
import 'package:curhatin/features/chatbot/pages/chatbot_page.dart';
import 'package:curhatin/features/mood/pages/mood_tracker_page.dart';
import 'package:curhatin/features/relaxation/pages/relaxation_page.dart';
import 'package:curhatin/screens/dashboard.dart';
import 'package:curhatin/screens/profile.dart';
import 'package:curhatin/widgets/curhatin_bottom_nav.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppSettings.instance.reset();
    AppSettings.instance.nowProvider = () => DateTime(2026, 12, 13, 12, 0);
  });

  tearDown(() {
    AppSettings.instance.reset();
  });

  testWidgets(
    'Dashboard memakai Background_1, logo curhatinlogo2, maskot 7 & 8, kartu fitur baru, serta menghapus elemen kotak kuning',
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

      findAssetImage('assets/image/Background_1.png');
      findAssetImage('assets/images/curhatinlogo2.png');
      findAssetImage('assets/image/maskot 7.png');
      findAssetImage('assets/image/maskot 8.png');

      expect(find.text('Asesmen Mandiri'), findsOneWidget);
      expect(find.text('Pojok Relaksasi'), findsOneWidget);
      expect(find.text('Jurnal Digital'), findsOneWidget);
      expect(find.text('Ngobrol dengan'), findsOneWidget);
      expect(find.text('Athena'), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Lihat Semua'), findsOneWidget);
      expect(find.text('Buka Jurnal'), findsOneWidget);
      expect(find.text('Mulai Chat'), findsOneWidget);
      expect(find.text('Ceritakan apa yang\nada di pikiranmu.'), findsOneWidget);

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
        const Offset(0, -280),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mulai Chat'));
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

  testWidgets(
    'Mengetuk Profil pada footer Dashboard membuka ProfilePage dengan activeIndex 2',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardPage(),
        ),
      );

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);
      final profileNav = tester.widget<CurhatinBottomNav>(
        find.byType(CurhatinBottomNav),
      );
      expect(profileNav.activeIndex, equals(2));
    },
  );

  testWidgets(
    'Sapaan Dashboard menampilkan nama akun yang login dan ikut berubah setelah kembali dari Profil',
    (WidgetTester tester) async {
      addTearDown(() => ApiService.currentUser = null);

      ApiService.currentUser = null;
      await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
      expect(find.text('Hai !!'), findsOneWidget);

      ApiService.currentUser = {'id': 9, 'name': 'Neno', 'role': 'user'};
      await tester.pumpWidget(
        MaterialApp(home: DashboardPage(key: UniqueKey())),
      );
      expect(find.text('Hai, Neno !!'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      ApiService.currentUser = {'id': 9, 'name': 'Neno Baru', 'role': 'user'};
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      expect(find.text('Hai, Neno Baru !!'), findsOneWidget);
    },
  );
}
