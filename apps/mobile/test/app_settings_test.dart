import 'package:curhatin/core/app_settings.dart';
import 'package:curhatin/screens/dashboard.dart';
import 'package:curhatin/screens/profile.dart';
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

  group('AppSettings unit tests', () {
    test('Mode Otomatis mengikuti jadwal 06:00–18:00 Terang dan 18:00–06:00 Gelap', () {
      final settings = AppSettings.instance;
      // Default aplikasi adalah Terang, termasuk pada malam hari
      settings.nowProvider = () => DateTime(2026, 12, 13, 22, 0);
      expect(settings.appearanceMode, AppAppearanceMode.light);
      expect(settings.isDark, isFalse);

      settings.setAppearanceMode(AppAppearanceMode.auto);

      settings.nowProvider = () => DateTime(2026, 12, 13, 6, 0);
      expect(settings.themeMode, ThemeMode.light);
      expect(settings.isDark, isFalse);

      settings.nowProvider = () => DateTime(2026, 12, 13, 12, 0);
      expect(settings.themeMode, ThemeMode.light);

      settings.nowProvider = () => DateTime(2026, 12, 13, 17, 59);
      expect(settings.themeMode, ThemeMode.light);

      settings.nowProvider = () => DateTime(2026, 12, 13, 18, 0);
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.isDark, isTrue);

      settings.nowProvider = () => DateTime(2026, 12, 13, 23, 30);
      expect(settings.themeMode, ThemeMode.dark);

      settings.nowProvider = () => DateTime(2026, 12, 14, 5, 59);
      expect(settings.themeMode, ThemeMode.dark);
    });

    test('Mode manual Terang dan Gelap mengabaikan jam sistem', () {
      final settings = AppSettings.instance;

      settings.nowProvider = () => DateTime(2026, 12, 13, 22, 0);
      settings.setAppearanceMode(AppAppearanceMode.light);
      expect(settings.themeMode, ThemeMode.light);
      expect(settings.isDark, isFalse);

      settings.nowProvider = () => DateTime(2026, 12, 13, 10, 0);
      settings.setAppearanceMode(AppAppearanceMode.dark);
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.isDark, isTrue);
    });

    test('Pergantian bahasa mengubah locale dan hasil terjemahan tr()', () {
      final settings = AppSettings.instance;

      expect(settings.locale, const Locale('id'));
      expect(settings.tr('Beranda', 'Home'), 'Beranda');

      settings.setLanguage(AppLanguage.en);
      expect(settings.locale, const Locale('en'));
      expect(settings.tr('Beranda', 'Home'), 'Home');
    });
  });

  testWidgets(
    'Mengubah Appearance ke Gelap dan Language ke English di ProfilePage langsung memperbarui DashboardPage',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: AppSettings.instance,
          builder: (context, _) => MaterialApp(
            themeMode: AppSettings.instance.themeMode,
            locale: AppSettings.instance.locale,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            home: const DashboardPage(),
          ),
        ),
      );

      // Pastikan awal dalam Bahasa Indonesia dan mode Terang (jam 12:00)
      expect(find.text('Asesmen Mandiri'), findsOneWidget);
      expect(find.text('Beranda'), findsOneWidget);

      // Buka ProfilePage lewat footer Profil
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      // Ubah Appearance menjadi Gelap
      final appearanceItem = find.byKey(const Key('profile_appearance_item'));
      await tester.ensureVisible(appearanceItem);
      await tester.pumpAndSettle();
      await tester.tap(appearanceItem);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(AppSettings.instance.isDark, isTrue);

      // Ubah Language menjadi English
      final languageItem = find.byKey(const Key('profile_language_item'));
      await tester.ensureVisible(languageItem);
      await tester.pumpAndSettle();
      await tester.tap(languageItem);
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(AppSettings.instance.isEnglish, isTrue);
      expect(find.text('Dark'), findsOneWidget);

      // Kembali ke DashboardPage melalui footer Home dan pastikan tema gelap & bahasa Inggris aktif
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(DashboardPage), findsOneWidget);

      expect(find.text('Self Assessment'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      final whiteLogoFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName ==
                'assets/images/logo_curhatin_putih.png',
      );
      expect(whiteLogoFinder, findsOneWidget);

      final nav = tester.widget<CurhatinBottomNav>(
        find.byType(CurhatinBottomNav),
      );
      expect(nav.activeIndex, equals(0));
    },
  );
}
