import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal13.dart';

class AssesmentSoal12 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal12({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 12,
      type: 'A', // D = Depresi, A = Kecemasan, S = Stres
      question: 'Aku khawatir orang lain akan menilaiku gagal karena belum lulus.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () {
         Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssesmentSoal13(session: session),
          ),
        );
      },
    );
  }
}