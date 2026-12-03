import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal11.dart';

class AssesmentSoal10 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal10({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 10,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa takut tidak bisa lulus tepat waktu.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal11(session: session),
          ),
        );
      },
    );
  }
}