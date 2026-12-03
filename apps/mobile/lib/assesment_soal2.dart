import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal3.dart';

class AssesmentSoal2 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal2({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 2,
      type: 'D', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Saya merasa tidak ada hal yang\nbisa kunantikan kedepannya.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal3(session: session),
          ),
        );
      },
    );
  }
}