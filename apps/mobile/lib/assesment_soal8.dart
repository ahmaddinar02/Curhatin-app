import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal9.dart';

class AssesmentSoal8 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal8({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 8,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa cemas berlebihan saat memikirkan bimbingan atau sidang.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal9(session: session),
          ),
        );
      },
    );
  }
}