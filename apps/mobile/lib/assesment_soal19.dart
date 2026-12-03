import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal20.dart';

class AssesmentSoal19 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal19({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 19,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa terlalu banyak energi terkuras untuk memikirkan tugas akhir.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal20(session: session),
          ),
        );
      },
    );
  }
}