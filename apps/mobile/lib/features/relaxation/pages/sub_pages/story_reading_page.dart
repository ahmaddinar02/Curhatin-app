import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../services/api_service.dart';
import '../../data/dummy_relaxation_data.dart';
import '../../models/relaxation_content_model.dart';
import '../../theme/relaxation_theme.dart';

const Color _readingNavyDeep = Color(0xFF002677);

/// Halaman Ruang Baca dengan background langit, hero maskot baca,
/// filter kategori dropdown, dan daftar kartu artikel pada panel putih.
class StoryReadingPage extends StatefulWidget {
  final bool isStory;

  const StoryReadingPage({super.key, this.isStory = false});

  @override
  State<StoryReadingPage> createState() => _StoryReadingPageState();
}

class _StoryReadingPageState extends State<StoryReadingPage> {
  List<String> _categories = [
    'Semua',
    'Kesehatan Mental',
    'Mindfulness',
    'Refleksi Diri',
  ];

  String _selectedCategory = 'Semua';
  List<RelaxationStory>? _remoteReadings;

  @override
  void initState() {
    super.initState();
    _fetchLibraryFromBackend();
  }

  Future<void> _fetchLibraryFromBackend() async {
    if (widget.isStory || !ApiService.isUserRole) return;
    final res = await ApiService.getRelaxationLibrary();
    if (!mounted || res['success'] != true) return;

    final rawList = res['data'];
    if (rawList is! List || rawList.isEmpty) return;

    final loaded = rawList
        .whereType<Map<String, dynamic>>()
        .map(RelaxationStory.fromJson)
        .toList();
    if (loaded.isEmpty) return;

    final nextCategories = <String>['Semua'];
    for (final item in loaded) {
      if (item.category.isNotEmpty && !nextCategories.contains(item.category)) {
        nextCategories.add(item.category);
      }
    }

    setState(() {
      _remoteReadings = loaded;
      _categories = nextCategories;
      if (!_categories.contains(_selectedCategory)) {
        _selectedCategory = 'Semua';
      }
    });
  }

  List<RelaxationStory> get _allItems => widget.isStory
      ? DummyRelaxationData.stories
      : (_remoteReadings ?? DummyRelaxationData.readings);

  List<RelaxationStory> get _filteredItems {
    final items = _allItems;
    if (_selectedCategory == 'Semua') {
      return items;
    }
    return items.where((item) => item.category == _selectedCategory).toList();
  }

  void _openArticle(RelaxationStory story) {
    final materiId = int.tryParse(story.id);
    if (materiId != null && !widget.isStory && ApiService.isUserRole) {
      ApiService.startRelaxationSession(
        materiId: materiId,
        fitur: 'pustaka',
        durationSeconds: (story.readingMinutes > 0 ? story.readingMinutes : 3) * 60,
        status: 'selesai',
      );
    }

    final headerTitle = widget.isStory ? 'Ruang Cerita' : 'Ruang Pustaka';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _StoryDetailPage(
          story: story,
          headerTitle: headerTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = widget.isStory ? 'Ruang Cerita' : 'Ruang Pustaka';
    final sectionTitle =
        widget.isStory ? 'Semua Cerita' : 'Daftar Ruang Pustaka';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RelaxationColors.heroGradientTop,
        body: Stack(
          children: [
            const _ReadingBackground(),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _ReadingTopBar(title: pageTitle),
                  ),
                  SliverToBoxAdapter(child: _buildHeroMascot()),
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
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  sectionTitle,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: RelaxationColors.navy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _buildCategoryFilterDropdown(),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Column(
                            key: const Key('reading_article_list'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children:
                                _filteredItems.map(_buildArticleCard).toList(),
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

  Widget _buildHeroMascot() {
    final assetPath = widget.isStory
        ? 'assets/image/maskot cerita.png'
        : 'assets/image/maskot baca.png';
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SizedBox(
        height: 190,
        child: Center(
          child: Transform.scale(
            scale: widget.isStory ? 1.0 : 1.35,
            child: Image.asset(
              assetPath,
              height: 190,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 190,
                child: Center(
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 72,
                    color: RelaxationColors.navy,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilterDropdown() {
    return PopupMenuButton<String>(
      key: const Key('reading_filter_dropdown'),
      initialValue: _selectedCategory,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: RelaxationColors.surfaceWhite,
      elevation: 6,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: RelaxationColors.cardBorder),
      ),
      onSelected: (category) => setState(() => _selectedCategory = category),
      itemBuilder: (_) => _categories.map((category) {
        final isSelected = category == _selectedCategory;
        return PopupMenuItem<String>(
          key: Key('reading_filter_item_$category'),
          value: category,
          height: 42,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? _readingNavyDeep
                      : RelaxationColors.textPrimary,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 12),
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: _readingNavyDeep,
                ),
              ],
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: _readingNavyDeep,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedCategory,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleCard(RelaxationStory story) {
    return GestureDetector(
      onTap: () => _openArticle(story),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: RelaxationColors.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: RelaxationColors.cardBorder),
          boxShadow: const [
            BoxShadow(
              color: RelaxationColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              story.title,
              style: RelaxationTextStyles.cardTitle,
            ),
            const SizedBox(height: 4),
            Text(
              story.author,
              style: RelaxationTextStyles.caption.copyWith(
                color: RelaxationColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              story.excerpt,
              style: RelaxationTextStyles.cardDescription,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ReadingCategoryChip(category: story.category),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Baca selengkapnya',
                      style: RelaxationTextStyles.cardAction,
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: RelaxationColors.navy,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingBackground extends StatelessWidget {
  const _ReadingBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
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
    );
  }
}

class _ReadingTopBar extends StatelessWidget {
  final String title;

  const _ReadingTopBar({required this.title});

  @override
  Widget build(BuildContext context) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: RelaxationColors.navy,
                ),
              ),
              const Text(
                'POJOK RELAKSASI',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF476496),
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReadingCategoryChip extends StatelessWidget {
  final String category;

  const _ReadingCategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color textColor;
    switch (category) {
      case 'Mindfulness':
        backgroundColor = const Color(0xFFD6F5EC);
        textColor = const Color(0xFF0F766E);
        break;
      case 'Refleksi Diri':
        backgroundColor = const Color(0xFFEDE9FF);
        textColor = const Color(0xFF5B21B6);
        break;
      default:
        backgroundColor = const Color(0xFFD9EEFF);
        textColor = const Color(0xFF1D62A8);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

/// Halaman detail bacaan dengan tema langit & panel putih Pojok Relaksasi.
class _StoryDetailPage extends StatelessWidget {
  final RelaxationStory story;
  final String headerTitle;

  const _StoryDetailPage({
    required this.story,
    required this.headerTitle,
  });

  List<Widget> _buildFormattedContent(String content) {
    final paragraphs = content.split('\n\n');
    final widgets = <Widget>[];

    for (final raw in paragraphs) {
      final paragraph = raw.trim();
      if (paragraph.isEmpty) continue;

      if (paragraph.startsWith('**')) {
        final closingIndex = paragraph.indexOf('**', 2);
        if (closingIndex != -1) {
          final heading = paragraph.substring(2, closingIndex).trim();
          final body = paragraph.substring(closingIndex + 2).trim();
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Text(
                heading,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: RelaxationColors.navy,
                ),
              ),
            ),
          );
          if (body.isNotEmpty) {
            widgets.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    color: RelaxationColors.textPrimary,
                    height: 1.65,
                  ),
                ),
              ),
            );
          }
          continue;
        }
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            paragraph,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              color: RelaxationColors.textPrimary,
              height: 1.65,
            ),
          ),
        ),
      );
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: RelaxationColors.heroGradientTop,
        body: Stack(
          children: [
            const _ReadingBackground(),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _ReadingTopBar(title: headerTitle),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 12),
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
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _ReadingCategoryChip(category: story.category),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            story.title,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: RelaxationColors.navy,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 15,
                                color: Color(0xFF476496),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                story.author,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF476496),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(
                            height: 1,
                            color: Color(0xFFE6ECF5),
                          ),
                          const SizedBox(height: 18),
                          ..._buildFormattedContent(story.content),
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
}
