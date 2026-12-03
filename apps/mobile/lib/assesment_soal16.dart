import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal17.dart';

class AssesmentSoal16 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal16({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 16,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku mudah tersinggung atau marah pada hal-hal kecil.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal17(session: session),
          ),
        );
      },
    );
  }
}