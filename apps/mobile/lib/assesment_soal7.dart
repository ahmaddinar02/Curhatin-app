import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal8.dart';

class AssesmentSoal7 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal7({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 7,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa hidup ini kurang bermakna.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal8(session: session),
          ),
        );
      },
    );
  }
}