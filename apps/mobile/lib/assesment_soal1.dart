import 'package:flutter/material.dart';

import 'assesment_soal2.dart';
import 'assesment_soal_layout.dart';

/// Soal 1. Di sini [AssesmentSession] dibuat, lalu dioper ke soal berikutnya.
class AssesmentSoal1 extends StatefulWidget {
  const AssesmentSoal1({super.key});

  @override
  State<AssesmentSoal1> createState() => _AssesmentSoal1State();
}

class _AssesmentSoal1State extends State<AssesmentSoal1> {
  final AssesmentSession _session = AssesmentSession();

  @override
  Widget build(BuildContext context) {
    return AssesmentQuestionLayout(
      number: 1,
      type: 'D', // D = Depresi, A = Kecemasan, S = Stres
      question:
          'Saya merasa kehilangan\nsemangat untuk mengerjakan\ntugas / skripsi / tugas akhir.',
      session: _session,
      onBack: null, // soal 1 tidak punya tombol "Sebelumnya"
      onNext: () => pushAssesmentPage(
        context,
        AssesmentSoal2(session: _session),
      ),
    );
  }
}