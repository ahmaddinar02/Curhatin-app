import 'package:flutter/material.dart';
import '../core/app_settings.dart';
import 'login_page_screens.dart';
import '../screens/dashboard.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F1C52),
              Color(0xFF14256E),
              Color(0xFF1B3599),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Dekorasi/Ilustrasi Bagian Bawah Menggunakan bordir_bawah
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Image.asset(
                'assets/image/bordir_bawah.png',
                fit: BoxFit.cover,
                width: size.width,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback jika file gambar belum dimasukkan
                  return const SizedBox.shrink();
                },
              ),
            ),

            // Konten Utama
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo di Atas
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Image.asset(
                        'assets/images/logo_curhatin_putih.png',
                        height: 52,
                        fit: BoxFit.contain,
                      ),
                    ),

                    // Ilustrasi & Teks di Tengah
                    Column(
                      children: [
                        SizedBox(
                          height: size.height * 0.35,
                          child: Image.asset(
                            'assets/image/logo_hero.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 280,
                                height: 220,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.image_rounded,
                                    size: 80,
                                    color: Colors.white70,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.3,
                            ),
                            children: [
                              TextSpan(
                                text: settings.tr(
                                  'Ruang Aman\n',
                                  'A Safe Space\n',
                                ),
                              ),
                              TextSpan(
                                text: settings.tr('Untuk ', 'For '),
                              ),
                              TextSpan(
                                text: settings.tr(
                                  'Setiap Cerita.',
                                  'Every Story.',
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF64B5F6),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Tombol Aksi di Bawah
                    Padding(
                      padding: const EdgeInsets.only(bottom: 30.0),
                      child: Column(
                        children: [
                          // Tombol Utama "Mulai Sekarang" -> Masuk ke LoginPage
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginPage(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3B82F6),
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    settings.tr(
                                      'Mulai Sekarang',
                                      'Get Started',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    '→',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const DashboardPage(),
                                ),
                                (route) => false,
                              );
                            },
                            child: Text(
                              settings.tr(
                                'Lanjutkan Tanpa Akun',
                                'Continue Without Account',
                              ),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}