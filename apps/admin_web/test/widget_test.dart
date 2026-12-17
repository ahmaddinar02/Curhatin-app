import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_web/main.dart';
import 'package:admin_web/services/admin_store.dart';

void main() {
  testWidgets(
    'Admin web login, navigate all dashboard modules, settings, and logout',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = AdminStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(CurhatinAdminApp(store: store));
      await tester.pumpAndSettle();

      // Verifikasi halaman login tampil pertama kali
      expect(find.text('Masuk ke Halaman Admin'), findsOneWidget);
      expect(find.text('Masuk Cepat (Mode Demo Admin)'), findsOneWidget);

      // Login sebagai demo admin
      await tester.tap(find.text('Masuk Cepat (Mode Demo Admin)'));
      await tester.pumpAndSettle();

      // Verifikasi Dashboard Ringkasan & semua sub-menu tampil di sidebar
      expect(find.text('Ringkasan Dashboard'), findsOneWidget);
      expect(find.text('Pengguna'), findsOneWidget);
      expect(find.text('Assesmen Mandiri'), findsWidgets);
      expect(find.text('Jurnal Digital'), findsWidgets);
      expect(find.text('Mood Tracker'), findsWidgets);
      expect(find.text('Forum Diskusi'), findsWidgets);
      expect(find.text('Pojok Relaksasi'), findsWidgets);
      expect(find.text('Athena AI'), findsWidgets);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      // Navigasi ke >. Pengguna
      await tester.tap(find.text('Pengguna').first);
      await tester.pumpAndSettle();
      expect(find.text('Pengguna, Role & Activity Log'), findsOneWidget);

      // Navigasi ke >. Assesmen Mandiri
      await tester.tap(find.text('Assesmen Mandiri').first);
      await tester.pumpAndSettle();
      expect(find.text('Assesmen Mandiri (DASS-21)'), findsOneWidget);

      // Navigasi ke >. Jurnal Digital
      await tester.tap(find.text('Jurnal Digital').first);
      await tester.pumpAndSettle();
      expect(find.text('Daftar Metadata Jurnal Digital'), findsOneWidget);

      // Navigasi ke >. Mood Tracker
      await tester.tap(find.text('Mood Tracker').first);
      await tester.pumpAndSettle();
      expect(find.text('Master Skala Mood (Tabel mood)'), findsOneWidget);

      // Navigasi ke >. Forum Diskusi
      await tester.tap(find.text('Forum Diskusi').first);
      await tester.pumpAndSettle();
      expect(find.text('Moderasi Komentar Terbaru'), findsOneWidget);

      // Navigasi ke >. Pojok Relaksasi
      await tester.tap(find.text('Pojok Relaksasi').first);
      await tester.pumpAndSettle();
      expect(find.text('Katalog Materi Relaksasi'), findsOneWidget);

      // Navigasi ke >. Athena AI
      await tester.tap(find.text('Athena AI').first);
      await tester.pumpAndSettle();
      expect(find.text('Athena AI — Monitor & Guardrails'), findsOneWidget);

      // Navigasi ke 2. Settings
      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(find.text('Settings (Pengaturan)'), findsOneWidget);

      // Klik 3. Logout dan konfirmasi dialog
      await tester.tap(find.text('Logout').first);
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi Logout'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();

      // Kembali ke halaman login
      expect(find.text('Masuk ke Halaman Admin'), findsOneWidget);
    },
  );
}
