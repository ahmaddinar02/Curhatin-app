import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_settings.dart';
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
/// header transparan + hero maskot, dan panel sheet melengkung berisi 5 aktivitas relaksasi.
class RelaxationPage extends StatelessWidget {
  const RelaxationPage({super.key});

  void _navigate(BuildContext context, RelaxationItem item) {
    Widget page;
    switch (item.type) {
      case RelaxationType.meditation:
        page = const MeditationPage();
        break;
      case RelaxationType.music:
        page = const MusicRelaxationPage();
        break;
      case RelaxationType.breathing:
        page = const BreathingPage();
        break;
      case RelaxationType.story:
        page = const StoryRoomPage();
        break;
      case RelaxationType.reading:
        page = const StoryReadingPage(isStory: false);
        break;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isDark = settings.isDark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: isDark
                ? CurhatinColors.scaffoldBg(true)
                : RelaxationColors.heroGradientTop,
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
                CurhatinColors.darkSkyOverlay(isDark),

                // Konten scrollable: top bar + hero + panel melengkung
                SafeArea(
                  bottom: false,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _buildTopBar(context, settings, isDark),
                      ),
                      const SliverToBoxAdapter(child: RelaxationHeroSection()),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: CurhatinColors.surface(isDark),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isDark
                                    ? const Color(0x40000000)
                                    : const Color(0x140B256B),
                                blurRadius: 18,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.only(top: 12, bottom: 28),
                          child: Column(
                            children: [
                              // Handle bar kecil di tengah atas sheet
                              Container(
                                width: 44,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 14),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF334155)
                                      : RelaxationColors.handleBar,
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
      },
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    AppSettings settings,
    bool isDark,
  ) {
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
                color: CurhatinColors.circleBtnBg(isDark),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: CurhatinColors.heading(isDark),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            settings.tr('POJOK RELAKSASI', 'RELAXATION CORNER'),
            style: RelaxationTextStyles.appBarTitle.copyWith(
              color: CurhatinColors.heading(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
