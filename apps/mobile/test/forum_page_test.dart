import 'package:curhatin/features/forum/pages/create_discussion_page.dart';
import 'package:curhatin/features/forum/pages/forum_page.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    ApiService.currentUser = null;
    ApiService.token = null;
  });
  testWidgets(
    'ForumPage memakai Background_1, header RUANG DISKUSI tanpa AppBar, daftar diskusi, dan tombol FAB tambah',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ForumPage(),
        ),
      );

      final bgFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/image/Background_1.png',
      );
      expect(bgFinder, findsOneWidget);

      final oldLogoFinder = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName ==
                'assets/images/curhatinlogo2.png',
      );
      expect(oldLogoFinder, findsNothing);

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('RUANG DISKUSI'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      expect(find.text('Anya Putri'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Akun role admin tidak dapat membuat diskusi dan menampilkan pesan error role',
    (WidgetTester tester) async {
      ApiService.currentUser = {
        'id': 1,
        'name': 'Admin Curhatin',
        'role': 'admin',
      };

      await tester.pumpWidget(
        const MaterialApp(
          home: ForumPage(),
        ),
      );

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(CreateDiscussionPage), findsNothing);
      expect(
        find.text(
          'Fitur forum diskusi hanya tersedia untuk akun dengan role user.',
        ),
        findsOneWidget,
      );
    },
  );
}
