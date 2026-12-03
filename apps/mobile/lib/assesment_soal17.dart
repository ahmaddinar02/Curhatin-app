import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal18.dart';

class AssesmentSoal17 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal17({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 17,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku sulit bersantai, bahkan saat sedang tidak mengerjakan skripsi.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal18(session: session),
          ),
        );
      },
    );
  }
}