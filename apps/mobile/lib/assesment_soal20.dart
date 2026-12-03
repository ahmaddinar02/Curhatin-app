import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal21.dart';

class AssesmentSoal20 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal20({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 20,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku sulit tidur atau tidurku tidak nyenyak karena memikirkan skripsi.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal21(session: session),
          ),
        );
      },
    );
  }
}