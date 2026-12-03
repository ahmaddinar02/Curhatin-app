import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal4.dart';

class AssesmentSoal3 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal3({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 3,
      type: 'D', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Saya merasa murung atau sedih\ntanpa alasan yang jelas.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
          Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal4(session: session),
          ),
        );
      },
    );
  }
}