import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal12.dart';

class AssesmentSoal11 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal11({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 11,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa panik tanpa sebab yang jelas.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal12(session: session),
          ),
        );
      },
    );
  }
}