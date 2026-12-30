import 'dart:convert';

import 'package:curhatin/auth/login_page_screens.dart';
import 'package:curhatin/core/app_settings.dart';
import 'package:curhatin/features/journal/journal_page_screens.dart';
import 'package:curhatin/features/mood/pages/mood_tracker_page.dart';
import 'package:curhatin/screens/profile.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:curhatin/widgets/curhatin_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() {
    ApiService.token = null;
    ApiService.testClient = null;
    ApiService.currentUser = {
      'id': 9,
      'name': 'Neno',
      'phone': '+6281100000010',
      'email': 'neno@curhatin.test',
      'role': 'user',
    };
    AppSettings.instance.reset();
    AppSettings.instance.nowProvider = () => DateTime(2026, 12, 13, 12, 0);
  });

  tearDown(() {
    ApiService.token = null;
    ApiService.testClient = null;
    ApiService.currentUser = null;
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

      // Judul halaman dan label footer
      expect(find.text('Profil'), findsNWidgets(2));
      expect(find.text('N'), findsOneWidget);
      expect(find.text('Neno'), findsOneWidget);
      expect(find.text('neno@curhatin.test'), findsOneWidget);

      expect(find.text('Informasi Pribadi'), findsOneWidget);
      expect(find.text('Riwayat Asesmen'), findsOneWidget);
      expect(find.text('Riwayat Mood'), findsOneWidget);
      expect(find.text('Jurnal Saya'), findsOneWidget);

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Konfigurasi'), findsOneWidget);

      const settingsItems = [
        'Pengaturan Pengingat',
        'Tampilan',
        'Bahasa',
        'Privasi & Keamanan',
        'Syarat & Ketentuan',
        'Tentang Curhatin',
        'Keluar',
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
      ApiService.token = 'token-neno';
      final user = Map<String, dynamic>.of(ApiService.currentUser!);
      var rejectUpdate = true;
      ApiService.testClient = MockClient((request) async {
        expect(request.url.path, endsWith('/profile'));
        expect(request.headers['Authorization'], 'Bearer token-neno');
        if (request.method == 'PUT') {
          if (rejectUpdate) {
            return http.Response(
              jsonEncode({'message': 'Email ini sudah digunakan akun lain.'}),
              422,
            );
          }
          user['name'] = jsonDecode(request.body)['nama'];
        }
        return http.Response(
          jsonEncode({
            'data': {'user': user},
          }),
          200,
        );
      });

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
      expect(find.text('Email ini sudah digunakan akun lain.'), findsOneWidget);
      expect(find.text('Neno'), findsOneWidget);

      rejectUpdate = false;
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

      await tester.tap(find.text('Riwayat Mood'));
      await tester.pumpAndSettle();
      expect(find.byType(MoodTrackerPage), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      final myJournals = find.text('Jurnal Saya');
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

      final languageItem = find.text('Bahasa');
      await tester.ensureVisible(languageItem);
      await tester.pumpAndSettle();
      await tester.tap(languageItem);
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
      expect(find.text('Bahasa'), findsNothing);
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

  testWidgets(
    'ProfilePage memuat data terbaru dari database dan memakai telepon jika email kosong',
    (WidgetTester tester) async {
      ApiService.token = 'token-neno';
      ApiService.testClient = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'data': {
              'user': {
                'id': 9,
                'name': 'Zaki',
                'phone': '+6281100000011',
                'email': null,
              },
            },
          }),
          200,
        ),
      );

      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pumpAndSettle();

      expect(find.text('Zaki'), findsOneWidget);
      expect(find.text('Z'), findsOneWidget);
      expect(find.text('+6281100000011'), findsOneWidget);
    },
  );

  testWidgets(
    'Tanpa akun, ProfilePage menampilkan Tamu dan tidak membuka form edit',
    (WidgetTester tester) async {
      ApiService.currentUser = null;
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      expect(find.text('Tamu'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_avatar_edit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit_profile_name_field')), findsNothing);
      expect(find.text('Silakan masuk untuk mengubah profil'), findsOneWidget);
    },
  );
}
