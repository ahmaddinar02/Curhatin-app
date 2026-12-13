import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../services/api_service.dart';
import '../data/dummy_relaxation_data.dart';
import '../models/relaxation_item_model.dart';
import '../theme/relaxation_theme.dart';
import '../widgets/relaxation_hero_section.dart';
import '../widgets/relaxation_menu_card.dart';
import 'sub_pages/breathing_page.dart';
import 'sub_pages/meditation_page.dart';
import 'sub_pages/music_relaxation_page.dart';
import 'sub_pages/story_reading_page.dart';
import 'sub_pages/story_room_page.dart';

/// Halaman utama Pojok Relaksasi dengan background Background_1.png,
/// header transparan + hero maskot, dan panel sheet putih berisi 5 aktivitas relaksasi.
class RelaxationPage extends StatelessWidget {
  const RelaxationPage({super.key});

  void _navigate(BuildContext context, RelaxationItem item) {
    Widget page;
    int materialId;
    switch (item.type) {
      case RelaxationType.meditation:
        page = const MeditationPage();
        materialId = 3;
        break;
      case RelaxationType.music:
        page = const MusicRelaxationPage();
        materialId = 1;
        break;
      case RelaxationType.breathing:
        page = const BreathingPage();
        materialId = 4;
        break;
      case RelaxationType.story:
        page = const StoryRoomPage();
        materialId = 5;
        break;
      case RelaxationType.reading:
        page = const StoryReadingPage(isStory: false);
        materialId = 2;
        break;
    }
    ApiService.logRelaxationUsage(materialId: materialId, status: 'berlangsung');
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RelaxationColors.heroGradientTop,
        body: Stack(
          children: [
            // Background sesuai instruksi: assets/image/Background_1.png
            Positioned.fill(
              child: Image.asset(
                'assets/image/Background_1.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        RelaxationColors.heroGradientTop,
                        RelaxationColors.heroGradientBottom,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Konten scrollable: top bar + hero + panel putih melengkung
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(context)),
                  const SliverToBoxAdapter(child: RelaxationHeroSection()),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: RelaxationColors.surfaceWhite,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x140B256B),
                            blurRadius: 18,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.only(top: 12, bottom: 28),
                      child: Column(
                        children: [
                          // Handle bar kecil di tengah atas sheet putih
                          Container(
                            width: 44,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: RelaxationColors.handleBar,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),

                          // Daftar 5 kartu aktivitas relaksasi
                          ...DummyRelaxationData.menuItems.map(
                            (item) => RelaxationMenuCard(
                              item: item,
                              onTap: () => _navigate(context, item),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RelaxationColors.surfaceWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: RelaxationColors.navy,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'POJOK RELAKSASI',
            style: RelaxationTextStyles.appBarTitle,
          ),
        ],
      ),
    );
  }
}
