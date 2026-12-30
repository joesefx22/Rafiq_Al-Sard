import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../repositories/quran_repository.dart';
import '../utils/quran_helpers.dart';
import 'glass_bottom_sheet.dart';

/// Glass bottom sheet allowing quick navigation to any Surah, Juz (1–30), or
/// Mushaf Page (1–604). Returns the chosen page number via `Navigator.pop<int>`.
class QuickJumpSheet extends StatefulWidget {
  final int currentPage;
  final int? currentJozz;

  const QuickJumpSheet({
    super.key,
    required this.currentPage,
    this.currentJozz,
  });

  @override
  State<QuickJumpSheet> createState() => _QuickJumpSheetState();
}

class _QuickJumpSheetState extends State<QuickJumpSheet>
    with SingleTickerProviderStateMixin {
  final QuranRepository _quranRepo = QuranRepository();
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _pageController = TextEditingController();

  List<Map<String, dynamic>> _surahs = [];
  bool _loadingSurahs = true;
  String _searchQuery = '';
  String? _pageError;
  bool _resolvingJozz = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _pageController.text = widget.currentPage.toString();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final list = await _quranRepo.getSurahStartPages();
      if (mounted) {
        setState(() {
          _surahs = list;
          _loadingSurahs = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingSurahs = false);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredSurahs {
    if (_searchQuery.trim().isEmpty) return _surahs;
    final normalized = QuranHelpers.normalizeArabicForSearch(_searchQuery);
    return _surahs.where((item) {
      final name = (item['sora_name'] ?? '').toString();
      final number = (item['sora'] ?? '').toString();
      return QuranHelpers.normalizeArabicForSearch(name)
              .contains(normalized) ||
          number == normalized;
    }).toList();
  }

  Future<void> _jumpToJozz(int jozz) async {
    if (_resolvingJozz) return;
    setState(() => _resolvingJozz = true);
    try {
      final page = await _quranRepo.getJozzStartPage(jozz);
      if (mounted && page != null) {
        Navigator.pop<int>(context, page);
      }
    } finally {
      if (mounted) setState(() => _resolvingJozz = false);
    }
  }

  void _submitPageNumber() {
    final raw = _pageController.text.trim();
    final normalized = raw
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed < 1 || parsed > 604) {
      setState(() => _pageError = 'أدخل رقم صفحة صحيح بين ١ و ٦٠٤');
      return;
    }
    Navigator.pop<int>(context, parsed);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.72;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: GlassBottomSheet(
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              height: maxHeight.clamp(380.0, 560.0).toDouble(),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppDesign.textSecondary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: AppDesign.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'انتقال سريع',
                      style: AppTypography.arabicTitle(
                        color: AppDesign.gold,
                        fontSize: 19,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'ص ${AppTypography.toArabicDigits(widget.currentPage)}',
                      style: AppTypography.caption(
                        color: AppDesign.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppDesign.bgDeep.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppDesign.glassBorder),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppDesign.gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppDesign.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    labelColor: AppDesign.gold,
                    unselectedLabelColor: AppDesign.textSecondary,
                    labelStyle: AppTypography.arabicBody(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: const [
                      Tab(text: 'السور'),
                      Tab(text: 'الأجزاء'),
                      Tab(text: 'الصفحة'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSurahsTab(),
                      _buildJozzTab(),
                      _buildPageTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildSurahsTab() {
    if (_loadingSurahs) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }

    final filtered = _filteredSurahs;

    return Column(
      children: [
        TextField(
          controller: _searchController,
          textAlign: TextAlign.right,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'ابحث باسم السورة أو رقمها...',
            prefixIcon: const Icon(Icons.search_rounded, color: AppDesign.gold),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppDesign.textSecondary,
                      size: 18,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'لا توجد سورة مطابقة للبحث',
                    style: AppTypography.caption(
                      color: AppDesign.textSecondary,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(
                    color: AppDesign.glassBorder,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final surah = filtered[index];
                    final soraNo = (surah['sora'] as num).toInt();
                    final name = (surah['sora_name'] ?? '').toString();
                    final startPage = (surah['page'] as num).toInt();

                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      leading: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppDesign.goldSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppDesign.gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          AppTypography.toArabicDigits(soraNo),
                          style: AppTypography.numberMedium(
                            color: AppDesign.gold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Text(
                        QuranHelpers.formatSurahTitle(name),
                        style: AppTypography.arabicBody(
                          color: AppDesign.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppDesign.surfaceLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ص ${AppTypography.toArabicDigits(startPage)}',
                          style: AppTypography.caption(
                            color: AppDesign.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      onTap: () => Navigator.pop<int>(context, startPage),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildJozzTab() {
    return Stack(
      children: [
        GridView.builder(
          padding: const EdgeInsets.symmetric(vertical: 4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.05,
          ),
          itemCount: 30,
          itemBuilder: (context, index) {
            final jozz = index + 1;
            final isCurrent = widget.currentJozz == jozz;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _jumpToJozz(jozz),
                child: AnimatedContainer(
                  duration: AppDesign.microDuration,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppDesign.gold.withValues(alpha: 0.22)
                        : AppDesign.surfaceLight.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrent
                          ? AppDesign.gold
                          : AppDesign.gold.withValues(alpha: 0.2),
                      width: isCurrent ? 1.4 : 0.9,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppTypography.toArabicDigits(jozz),
                        style: AppTypography.numberMedium(
                          color: isCurrent
                              ? AppDesign.gold
                              : AppDesign.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'جزء',
                        style: AppTypography.caption(
                          color: isCurrent
                              ? AppDesign.gold
                              : AppDesign.textSecondary,
                          fontSize: 10,
                        ).copyWith(height: 1.1),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (_resolvingJozz)
          Positioned.fill(
            child: ColoredBox(
              color: AppDesign.bgDeep.withValues(alpha: 0.45),
              child: const Center(
                child: CircularProgressIndicator(color: AppDesign.gold),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPageTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'أدخل رقم الصفحة (١ إلى ٦٠٤)',
            textAlign: TextAlign.center,
            style: AppTypography.arabicBody(
              color: AppDesign.textSecondary,
              fontSize: 14.5,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _pageController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
              LengthLimitingTextInputFormatter(3),
            ],
            style: AppTypography.numberLarge(
              color: AppDesign.gold,
              fontSize: 28,
            ),
            onSubmitted: (_) => _submitPageNumber(),
            onChanged: (_) {
              if (_pageError != null) {
                setState(() => _pageError = null);
              }
            },
            decoration: InputDecoration(
              hintText: '١ - ٦٠٤',
              errorText: _pageError,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              _quickPageChip('البداية', 1),
              _quickPageChip('المنتصف', 302),
              _quickPageChip('الخاتمة', 604),
            ],
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _submitPageNumber,
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            label: Text(
              'انتقال للصفحة',
              style: AppTypography.arabicBody(
                color: AppDesign.bgDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickPageChip(String label, int page) {
    return ActionChip(
      backgroundColor: AppDesign.surfaceLight,
      side: BorderSide(color: AppDesign.gold.withValues(alpha: 0.3)),
      label: Text(
        '$label (${AppTypography.toArabicDigits(page)})',
        style: AppTypography.caption(color: AppDesign.gold, fontSize: 12.5),
      ),
      onPressed: () => Navigator.pop<int>(context, page),
    );
  }
}
