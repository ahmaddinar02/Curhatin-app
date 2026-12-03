import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal7.dart';

class AssesmentSoal6 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal6({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 6,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Saya sulit memulai mengerjakan sesuatu bahkan hal kecil sekalipun.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
       Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal7(session: session),
          ),
        );
      },
    );
  }
}