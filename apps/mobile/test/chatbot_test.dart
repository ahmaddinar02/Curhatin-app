import 'dart:convert';

import 'package:curhatin/features/chatbot/pages/chatbot_page.dart';
import 'package:curhatin/features/chatbot/widgets/chat_message_bubble.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() {
    ApiService.testClient = null;
    ApiService.token = null;
    ApiService.currentUser = null;
  });

  tearDown(() {
    ApiService.testClient = null;
    ApiService.token = null;
    ApiService.currentUser = null;
  });

  testWidgets(
    'Bubble balasan tanpa profile dan maskot hanya muncul di balasan terakhir',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatbotPage(),
        ),
      );

      // Kirim pesan pertama
      await tester.enterText(find.byType(TextField), 'Halo');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Kirim pesan kedua
      await tester.enterText(find.byType(TextField), 'Aku merasa cemas');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Tidak ada avatar/profile ClipOval di dalam ChatMessageBubble
      expect(
        find.descendant(
          of: find.byType(ChatMessageBubble),
          matching: find.byType(ClipOval),
        ),
        findsNothing,
      );

      // Maskot aplikasi hanya muncul 1 kali (di balasan terakhir saja)
      final mascotFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/image/maskot.png',
      );
      expect(mascotFinder, findsOneWidget);

      // Pill top bar kanan atas (percakapan baru & delete) tampil
      expect(find.byIcon(Icons.edit_square), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Tombol percakapan baru & delete berfungsi dan pop-up riwayat tampilkan maks 10 chat',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatbotPage(),
        ),
      );

      // Kirim chat baru dengan judul unik
      await tester.enterText(find.byType(TextField), 'Curhat ujian besok');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // Tekan tombol percakapan baru di pojok kanan atas
      await tester.tap(find.byIcon(Icons.edit_square));
      await tester.pumpAndSettle();
      expect(
        find.text('Halo, ada yang ingin kamu\ntanyakan...?'),
        findsOneWidget,
      );

      // Buka pop-up riwayat lewat tombol kiri bawah (=)
      await tester.tap(find.byIcon(Icons.drag_handle_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Percakapan baru'), findsOneWidget);
      expect(find.text('Curhat ujian besok'), findsOneWidget);
      expect(find.text('Masalah pertemanan'), findsOneWidget);
      // Total ada 11 sesi (1 baru + 10 dummy), yang ditampilkan harus maks 10
      expect(find.text('Berbagi kabar baik'), findsNothing);

      // Pilih riwayat "Curhat ujian besok" dan cek apakah terbuka
      await tester.tap(find.text('Curhat ujian besok'));
      await tester.pumpAndSettle();
      expect(find.text('Curhat ujian besok'), findsOneWidget);

      // Hapus percakapan lewat tombol delete di pojok kanan atas
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('Halo, ada yang ingin kamu\ntanyakan...?'),
        findsOneWidget,
      );
      expect(find.text('Percakapan dihapus'), findsOneWidget);

      // Cek di riwayat bahwa "Curhat ujian besok" sudah terhapus
      await tester.tap(find.byIcon(Icons.drag_handle_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Curhat ujian besok'), findsNothing);
    },
  );

  testWidgets(
    'ChatbotPage memuat 10 riwayat sesi, isi pesan, mengirim ke API Gemini, dan menghapus sesi di backend',
    (WidgetTester tester) async {
      var deletedCalled = false;
      final sessions = [
        {
          'id': '10',
          'title': 'Cerita hari ini dari server',
          'status': 'aktif',
          'updated_at': '2026-12-13T10:00:00Z',
          'messages_count': 2,
        },
      ];

      ApiService.currentUser = {
        'id': 2,
        'nama': 'Naufal Ahmad',
        'role': 'user',
      };
      ApiService.testClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/chatbot/sessions')) {
          return http.Response(
            jsonEncode({'status': 'success', 'data': sessions}),
            200,
          );
        }

        if (request.method == 'GET' &&
            path.endsWith('/chatbot/sessions/10/messages')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'session': sessions.first,
              'data': [
                {
                  'id': '101',
                  'session_id': '10',
                  'sender': 'user',
                  'text': 'Pesan lama dari database',
                  'timestamp': '2026-12-13T09:59:00Z',
                },
                {
                  'id': '102',
                  'session_id': '10',
                  'sender': 'bot',
                  'text': 'Balasan Athena lama dari database',
                  'timestamp': '2026-12-13T10:00:00Z',
                },
              ],
            }),
            200,
          );
        }

        if (request.method == 'POST' && path.endsWith('/chatbot/messages')) {
          final reqBody = jsonDecode(request.body) as Map<String, dynamic>;
          expect(reqBody['session_id'], equals(10));
          expect(reqBody['message'], equals('Lanjut curhat nih'));
          return http.Response(
            jsonEncode({
              'status': 'success',
              'session': sessions.first,
              'user_message': {
                'id': '103',
                'session_id': '10',
                'sender': 'user',
                'text': 'Lanjut curhat nih',
                'timestamp': '2026-12-13T10:05:00Z',
              },
              'bot_message': {
                'id': '104',
                'session_id': '10',
                'sender': 'bot',
                'text': 'Balasan langsung dari Gemini API!',
                'timestamp': '2026-12-13T10:05:02Z',
              },
            }),
            201,
          );
        }

        if (request.method == 'DELETE' &&
            path.endsWith('/chatbot/sessions/10')) {
          deletedCalled = true;
          return http.Response(
            jsonEncode({'status': 'success', 'message': 'Percakapan dihapus'}),
            200,
          );
        }

        return http.Response(jsonEncode({'status': 'error'}), 404);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: ChatbotPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Buka pop-up riwayat, judul sesi dari backend tampil
      await tester.tap(find.byIcon(Icons.drag_handle_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Cerita hari ini dari server'), findsOneWidget);

      // Pilih sesi dari server -> pesan dimuat
      await tester.tap(find.text('Cerita hari ini dari server'));
      await tester.pumpAndSettle();
      expect(find.text('Pesan lama dari database'), findsOneWidget);
      expect(find.text('Balasan Athena lama dari database'), findsOneWidget);

      // Kirim pesan baru -> mendapat balasan dari API Gemini
      await tester.enterText(find.byType(TextField), 'Lanjut curhat nih');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Lanjut curhat nih'), findsOneWidget);
      expect(find.text('Balasan langsung dari Gemini API!'), findsOneWidget);

      // Hapus percakapan -> memanggil DELETE /api/chatbot/sessions/10
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      expect(deletedCalled, isTrue);

      await tester.tap(find.byIcon(Icons.drag_handle_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Cerita hari ini dari server'), findsNothing);
    },
  );

  testWidgets(
    'Akun dengan role admin ditolak mengirim pesan chatbot',
    (WidgetTester tester) async {
      ApiService.currentUser = {
        'id': 1,
        'nama': 'Admin Curhatin',
        'role': 'admin',
      };

      await tester.pumpWidget(
        const MaterialApp(
          home: ChatbotPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Coba kirim');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(
        find.text('Fitur chatbot hanya tersedia untuk akun dengan role user.'),
        findsOneWidget,
      );
    },
  );
}
