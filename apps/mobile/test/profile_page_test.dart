import 'package:curhatin/auth/login_page_screens.dart';
import 'package:curhatin/core/app_settings.dart';
import 'package:curhatin/features/journal/journal_page_screens.dart';
import 'package:curhatin/features/mood/pages/mood_tracker_page.dart';
import 'package:curhatin/screens/profile.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:curhatin/widgets/curhatin_bottom_nav.dart';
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
    'ProfilePage menampilkan Background_1, avatar inisial N, semua menu akun & settings, dan footer aktif di Profil',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilePage(),
        ),
      );

      final bgFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/Background_1.png',
      );
      expect(bgFinder, findsOneWidget);

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('N'), findsOneWidget);
      expect(find.text('Naufal Ahmad Dinar'), findsOneWidget);
      expect(find.text('dinar@example.com'), findsOneWidget);

      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Assessment History'), findsOneWidget);
      expect(find.text('Mood History'), findsOneWidget);
      expect(find.text('My Journals'), findsOneWidget);

      expect(find.text('Settings Page'), findsOneWidget);
      expect(find.text('Configuration'), findsOneWidget);

      const settingsItems = [
        'Reminder Settings',
        'Appearance',
        'Language',
        'Privacy & Security',
        'Terms & Conditions',
        'About Curhatin',
        'Logout',
      ];
      for (final item in settingsItems) {
        expect(find.text(item), findsOneWidget);
      }

      expect(find.text('Notifications'), findsNothing);
      expect(find.text('Change Password'), findsNothing);

      final nav = tester.widget<CurhatinBottomNav>(
        find.byType(CurhatinBottomNav),
      );
      expect(nav.activeIndex, equals(2));
    },
  );

  testWidgets(
    'Mengetuk ikon edit avatar membuka form Edit Profile dan memperbarui nama serta inisial',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilePage(),
        ),
      );

      await tester.tap(find.byKey(const Key('profile_avatar_edit')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('edit_profile_name_field')),
        'Ahmad Dinar',
      );
      await tester.tap(find.byKey(const Key('edit_profile_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Ahmad Dinar'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk Mood History membuka MoodTrackerPage dan My Journals membuka JournalPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilePage(),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mood History'));
      await tester.pumpAndSettle();
      expect(find.byType(MoodTrackerPage), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      final myJournals = find.text('My Journals');
      await tester.ensureVisible(myJournals);
      await tester.pumpAndSettle();
      await tester.tap(myJournals);
      await tester.pumpAndSettle();
      expect(find.byType(JournalPage), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk Language membuka pilihan bahasa dan memilih English memperbarui label trailing',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilePage(),
        ),
      );

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();

      final languageItem = find.text('Language');
      await tester.ensureVisible(languageItem);
      await tester.pumpAndSettle();
      await tester.tap(languageItem);
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('English'), findsOneWidget);
    },
  );

  testWidgets(
    'Mengetuk Logout membuka konfirmasi, menghapus sesi, dan berpindah ke LoginPage',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ApiService.token = 'dummy-token';
      ApiService.currentUser = {'id': 2, 'nama': 'Naufal Ahmad', 'role': 'user'};

      await tester.pumpWidget(
        const MaterialApp(
          home: ProfilePage(),
        ),
      );

      final logoutBtn = find.byKey(const Key('profile_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.pumpAndSettle();
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Apakah Anda yakin ingin keluar dari akun ini?'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(ApiService.token, isNull);
      expect(ApiService.currentUser, isNull);
      expect(find.byType(LoginPage), findsOneWidget);
    },
  );
}
