import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal16.dart';

class AssesmentSoal15 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal15({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 15,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku merasa kewalahan dengan banyaknya revisi atau tuntutan yang harus dikerjakan.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal16(session: session),
          ),
        );
      },
    );
  }
}