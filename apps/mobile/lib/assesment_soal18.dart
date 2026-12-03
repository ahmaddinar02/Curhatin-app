import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal19.dart';

class AssesmentSoal18 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal18({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 18,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa tidak sabaran ketika ada hal yang menghambat progresku.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal19(session: session),
          ),
        );
      },
    );
  }
}