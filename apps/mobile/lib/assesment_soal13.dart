import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal14.dart';

class AssesmentSoal13 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal13({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 13,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Tubuhku terasa tegang atau gemetar saat memikirkan tugas akhir.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal14(session: session),
          ),
        );
      },
    );
  }
}