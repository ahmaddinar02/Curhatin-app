import 'dart:convert';

import 'package:curhatin/features/relaxation/pages/sub_pages/breathing_complete_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/breathing_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_complete_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/meditation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/music_relaxation_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_reading_page.dart';
import 'package:curhatin/features/relaxation/pages/sub_pages/story_room_page.dart';
import 'package:curhatin/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() {
    ApiService.testClient = null;
    ApiService.token = null;
    ApiService.currentUser = {'id': 2, 'nama': 'Nadia Putri', 'role': 'user'};
  });

  tearDown(() {
    ApiService.testClient = null;
    ApiService.token = null;
    ApiService.currentUser = null;
  });

  testWidgets(
    'MeditationPage memuat data dari backend dan mencatat sesi mulai hingga selesai',
    (WidgetTester tester) async {
      var sessionStarted = false;
      var sessionCompleted = false;

      ApiService.testClient = MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/relaxation/meditation')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'duration_options': [3, 5, 10],
              'ambient_sounds': ['Suara Alam', 'Hujan Tenang', 'Angin Hutan'],
              'data': [
                {
                  'id': '6',
                  'id_materi': 6,
                  'judul': 'Lepaskan Cemas & Stres',
                  'title': 'Lepaskan Cemas & Stres',
                  'durasi_menit': 10,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'POST' && path.endsWith('/relaxation/sessions')) {
          sessionStarted = true;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'streak': 5,
              'data': {'id': '99', 'status': 'berlangsung'},
            }),
            201,
          );
        }
        if (request.method == 'PATCH' &&
            path.endsWith('/relaxation/sessions/99')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['status'] == 'selesai') {
            sessionCompleted = true;
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'streak': 5,
              'data': {'id': '99', 'status': 'selesai'},
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: MeditationPage(
            sessionTickDuration: Duration(milliseconds: 50),
            overrideSessionSeconds: 6,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mulai Sesi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.byType(MeditationCompletePage), findsOneWidget);
      expect(sessionStarted, isTrue);
      expect(sessionCompleted, isTrue);
    },
  );

  testWidgets(
    'BreathingPage memuat streak dari backend dan mengirim status selesai',
    (WidgetTester tester) async {
      var completedSent = false;

      ApiService.testClient = MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/relaxation/breathing')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'duration_options': [1, 3, 5],
              'streak': 9,
              'data': [
                {
                  'id': '4',
                  'id_materi': 4,
                  'judul': 'Pernapasan 4-4-4',
                  'inhale_seconds': 4,
                  'hold_seconds': 4,
                  'exhale_seconds': 4,
                  'rounds': 15,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'POST' && path.endsWith('/relaxation/sessions')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'streak': 9,
              'data': {'id': '77', 'status': 'berlangsung'},
            }),
            201,
          );
        }
        if (request.method == 'PATCH' &&
            path.endsWith('/relaxation/sessions/77')) {
          completedSent = true;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'streak': 9,
              'data': {'id': '77', 'status': 'selesai'},
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: BreathingPage(
            tickDuration: Duration(milliseconds: 40),
            overrideTotalSeconds: 8,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Latihan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(find.byType(BreathingCompletePage), findsOneWidget);
      expect(find.text('9 Hari'), findsOneWidget);
      expect(completedSent, isTrue);
    },
  );

  testWidgets(
    'MusicRelaxationPage, StoryReadingPage, dan StoryRoomPage memuat konten dari backend API',
    (WidgetTester tester) async {
      var musicLogged = false;
      var libraryLogged = false;
      var storyLogged = false;

      ApiService.testClient = MockClient((request) async {
        final path = request.url.path;
        if (request.method == 'GET' && path.endsWith('/relaxation/music')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {
                  'id': '101',
                  'title': 'Lagu Server Pertama',
                  'artist': 'Athena Sound',
                  'category': 'Tenang',
                  'duration': '03:20',
                  'duration_seconds': 200,
                },
                {
                  'id': '102',
                  'title': 'Lagu Server Tenang',
                  'artist': 'Athena Sound',
                  'category': 'Tenang',
                  'duration': '04:00',
                  'duration_seconds': 240,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'GET' && path.endsWith('/relaxation/library')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {
                  'id': '201',
                  'title': 'Artikel Database Pustaka',
                  'author': 'Dr. Server',
                  'excerpt': 'Ringkasan dari database',
                  'content': 'Konten lengkap artikel dari database.',
                  'reading_minutes': 4,
                  'category': 'Mindfulness',
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'GET' && path.endsWith('/relaxation/stories')) {
          return http.Response(
            jsonEncode({
              'status': 'success',
              'data': [
                {
                  'id': '301',
                  'title': 'Cerita Pembuka Database',
                  'author': 'Rintik Sedu',
                  'description': 'Deskripsi pembuka',
                  'duration': '4 mnt 0 dtk',
                  'duration_seconds': 240,
                },
                {
                  'id': '302',
                  'title': 'Cerita Audio Database',
                  'author': 'Rintik Sedu',
                  'description': 'Deskripsi cerita dari database',
                  'duration': '5 mnt 10 dtk',
                  'duration_seconds': 310,
                },
              ],
            }),
            200,
          );
        }
        if (request.method == 'POST' && path.endsWith('/relaxation/sessions')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['fitur'] == 'musik') musicLogged = true;
          if (body['fitur'] == 'pustaka') libraryLogged = true;
          if (body['fitur'] == 'cerita') storyLogged = true;
          return http.Response(
            jsonEncode({
              'status': 'success',
              'streak': 4,
              'data': {'id': '88', 'status': 'selesai'},
            }),
            201,
          );
        }
        return http.Response('{}', 404);
      });

      // 1. Musik Relaksasi
      await tester.pumpWidget(const MaterialApp(home: MusicRelaxationPage()));
      await tester.pumpAndSettle();
      final targetTrack = find.text('Lagu Server Tenang').first;
      expect(targetTrack, findsOneWidget);
      await tester.ensureVisible(targetTrack);
      await tester.pumpAndSettle();
      await tester.tap(targetTrack);
      await tester.pump();
      expect(musicLogged, isTrue);

      // 2. Ruang Pustaka
      await tester.pumpWidget(
        const MaterialApp(home: StoryReadingPage(isStory: false)),
      );
      await tester.pumpAndSettle();
      final targetArticle = find.text('Artikel Database Pustaka');
      expect(targetArticle, findsOneWidget);
      await tester.ensureVisible(targetArticle);
      await tester.pumpAndSettle();
      await tester.tap(targetArticle);
      await tester.pumpAndSettle();
      expect(find.text('Konten lengkap artikel dari database.'), findsOneWidget);
      expect(libraryLogged, isTrue);

      // 3. Ruang Cerita
      await tester.pumpWidget(
        const MaterialApp(key: ValueKey('story_room_app'), home: StoryRoomPage()),
      );
      await tester.pumpAndSettle();
      final targetStory = find.text('Cerita Audio Database').first;
      expect(targetStory, findsOneWidget);
      await tester.ensureVisible(targetStory);
      await tester.pumpAndSettle();
      await tester.tap(targetStory);
      await tester.pump();
      expect(storyLogged, isTrue);
    },
  );
}
