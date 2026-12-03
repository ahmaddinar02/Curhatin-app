import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal6.dart';

class AssesmentSoal5 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal5({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 5,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Saya mulai kehilangan minat pada hal-hal yang biasa kusukai / hobi.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
      Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal6(session: session),
          ),
        );
      },
    );
  }
}