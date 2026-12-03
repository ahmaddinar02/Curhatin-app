import 'package:flutter/material.dart';

import 'assesment_soal_layout.dart';
import 'assesment_soal5.dart';

class AssesmentSoal4 extends StatelessWidget {
  final AssesmentSession session;

  const AssesmentSoal4({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 4,
      type: 'D', // D = Depresi, A = Kecemasan, S = Stres (cocokkan dengan kunci skormu)
      question:
          'Saya merasa tidak berharga karena\nprogres tugas kuliah / tugas akhirku\ntidak sesuai harapan.',
      session: session,
      onBack: () => Navigator.of(context).pop(),
      onNext: () => pushAssesmentPage(
        context,
        AssesmentSoal5(session: session),
      ),
    );
  }
}