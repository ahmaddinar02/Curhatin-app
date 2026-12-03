import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal10.dart';

class AssesmentSoal9 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal9({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 9,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Jantungku berdebar atau berkeringat saat membayangkan bertemu dosen pembimbing.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal10(session: session),
          ),
        );
      },
    );
  }
}