import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../repositories/settings_repository.dart';
import 'glass_bottom_sheet.dart';

/// Glass bottom sheet for switching reader view mode (Full Page / Flexible
/// Mushaf / Cards), Mushaf theme (`parchment` / `night` / `amoled`), and Quran
/// font size.
class ReaderSettingsSheet extends StatefulWidget {
  final String viewMode;
  final MushafThemeMode themeMode;
  final double fontSize;
  final ValueChanged<String> onViewModeChanged;
  final ValueChanged<MushafThemeMode> onThemeChanged;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double>? onFontSizeChangeEnd;

  const ReaderSettingsSheet({
    super.key,
    required this.viewMode,
    required this.themeMode,
    required this.fontSize,
    required this.onViewModeChanged,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
    this.onFontSizeChangeEnd,
  });

  @override
  State<ReaderSettingsSheet> createState() => _ReaderSettingsSheetState();
}

class _ReaderSettingsSheetState extends State<ReaderSettingsSheet> {
  late String _viewMode;
  late MushafThemeMode _themeMode;
  late double _fontSize;

  @override
  void initState() {
    super.initState();
    _viewMode = SettingsRepository.normalizeSessionViewMode(widget.viewMode);
    _themeMode = widget.themeMode;
    _fontSize = widget.fontSize.clamp(18.0, 34.0).toDouble();
  }

  void _selectViewMode(String mode) {
    if (_viewMode == mode) return;
    setState(() => _viewMode = mode);
    widget.onViewModeChanged(mode);
  }

  void _selectTheme(MushafThemeMode mode) {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    widget.onThemeChanged(mode);
  }

  void _updateFontSize(double value, {bool persistEnd = false}) {
    final clamped = value.clamp(18.0, 34.0).toDouble();
    setState(() => _fontSize = clamped);
    widget.onFontSizeChanged(clamped);
    if (persistEnd) {
      widget.onFontSizeChangeEnd?.call(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewPalette = AppDesign.mushafPalette(_themeMode);
    final isFullPage = _viewMode == SettingsRepository.viewModeFullPage;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: GlassBottomSheet(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      Icons.tune_rounded,
                      color: AppDesign.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'إعدادات القراءة',
                      style: AppTypography.arabicTitle(
                        color: AppDesign.gold,
                        fontSize: 19,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // View mode segmented switch
                Text(
                  'طريقة العرض',
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppDesign.bgDeep.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppDesign.glassBorder),
                  ),
                  child: Row(
                    children: [
                      _viewModeOption(
                        mode: SettingsRepository.viewModeFullPage,
                        label: 'صفحة كاملة',
                        icon: Icons.menu_book_rounded,
                      ),
                      const SizedBox(width: 4),
                      _viewModeOption(
                        mode: SettingsRepository.viewModeMushaf,
                        label: 'مصحف مرن',
                        icon: Icons.auto_stories_rounded,
                      ),
                      const SizedBox(width: 4),
                      _viewModeOption(
                        mode: SettingsRepository.viewModeCards,
                        label: 'بطاقات',
                        icon: Icons.view_agenda_rounded,
                      ),
                    ],
                  ),
                ),
                if (isFullPage) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: AppDesign.gold,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'في وضع الصفحة الكاملة يُضبط حجم الخط تلقائياً ليلائم الشاشة كاملة دون تمرير',
                          style: AppTypography.caption(
                            color: AppDesign.gold.withValues(alpha: 0.9),
                            fontSize: 12,
                          ).copyWith(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),

                // Theme selector
                Text(
                  'نمط الصفحة',
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _themeOption(MushafThemeMode.parchment, 'ورقي'),
                    const SizedBox(width: 10),
                    _themeOption(MushafThemeMode.night, 'ليلي'),
                    const SizedBox(width: 10),
                    _themeOption(MushafThemeMode.amoled, 'أسود'),
                  ],
                ),
                const SizedBox(height: 18),

                // Font size slider
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'حجم الخط',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          color: AppDesign.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesign.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isFullPage
                            ? 'تلقائي'
                            : AppTypography.toArabicDigits(_fontSize.round()),
                        style: isFullPage
                            ? AppTypography.caption(
                                color: AppDesign.gold,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              )
                            : AppTypography.numberMedium(
                                color: AppDesign.gold,
                                fontSize: 14,
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedOpacity(
                  duration: AppDesign.fastDuration,
                  opacity: isFullPage ? 0.42 : 1.0,
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: isFullPage || _fontSize <= 18
                            ? null
                            : () => _updateFontSize(
                                  _fontSize - 1,
                                  persistEnd: true,
                                ),
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                        color: AppDesign.gold,
                      ),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 18.0,
                          max: 34.0,
                          divisions: 16,
                          label: '${_fontSize.round()}',
                          onChanged: isFullPage
                              ? null
                              : (value) => _updateFontSize(value),
                          onChangeEnd: isFullPage
                              ? null
                              : (value) =>
                                  widget.onFontSizeChangeEnd?.call(value),
                        ),
                      ),
                      IconButton(
                        onPressed: isFullPage || _fontSize >= 34
                            ? null
                            : () => _updateFontSize(
                                  _fontSize + 1,
                                  persistEnd: true,
                                ),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                        color: AppDesign.gold,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Live Quran preview
                AnimatedContainer(
                  duration: AppDesign.fastDuration,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: previewPalette.background,
                    borderRadius: BorderRadius.circular(AppDesign.radius14),
                    border: Border.all(
                      color: previewPalette.border,
                      width: 1.1,
                    ),
                  ),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.quranAyah(
                      color: previewPalette.text,
                      fontSize: isFullPage ? 20.0 : _fontSize,
                      height: 1.85,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _viewModeOption({
    required String mode,
    required String label,
    required IconData icon,
  }) {
    final selected = _viewMode == mode;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _selectViewMode(mode),
          child: AnimatedContainer(
            duration: AppDesign.microDuration,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            decoration: BoxDecoration(
              color: selected
                  ? AppDesign.gold.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? AppDesign.gold.withValues(alpha: 0.6)
                    : Colors.transparent,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? AppDesign.gold : AppDesign.textSecondary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.arabicBody(
                    color: selected ? AppDesign.gold : AppDesign.textSecondary,
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ).copyWith(height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _themeOption(MushafThemeMode mode, String label) {
    final palette = AppDesign.mushafPalette(mode);
    final selected = _themeMode == mode;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _selectTheme(mode),
          child: AnimatedContainer(
            duration: AppDesign.microDuration,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppDesign.gold
                    : palette.border.withValues(alpha: 0.5),
                width: selected ? 2.2 : 1.0,
              ),
              boxShadow: selected ? AppDesign.shadowGlow : null,
            ),
            child: Column(
              children: [
                Text(
                  'أ ب ج',
                  style: AppTypography.quranAyah(
                    color: palette.text,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTypography.caption(
                    color: selected
                        ? (mode == MushafThemeMode.parchment
                            ? const Color(0xFF6B4C0E)
                            : AppDesign.gold)
                        : palette.secondaryText,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
