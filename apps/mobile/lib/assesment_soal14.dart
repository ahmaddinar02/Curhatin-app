import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal15.dart';

class AssesmentSoal14 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal14({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 14,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku sulit  tenang karena terus membayangkan hal terburuk yang bisa terjadi.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal15(session: session),
          ),
        );
      },
    );
  }
}