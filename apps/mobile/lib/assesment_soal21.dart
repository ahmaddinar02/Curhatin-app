import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_hasil_page.dart';

class AssesmentSoal21 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal21({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 21,
      type: 'S', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa gampang gelisah\natau tidak bisa diam.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
        final scores = session.scores; // sudah dikali 2

        pushAssesmentPage(
          context,
          AssesmentHasilPage(
            depresi: scores['depresi']! ~/ 2,     // balik ke jumlah mentah
            kecemasan: scores['kecemasan']! ~/ 2,
            stres: scores['stres']! ~/ 2,
          ),
        );
      },
    );
  }
}