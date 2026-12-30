import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/backup_service.dart';
import '../../repositories/mistake_repository.dart';
import '../../repositories/mutashabih_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  final SettingsRepository? settingsRepository;
  final MistakeRepository? mistakeRepository;
  final MutashabihRepository? mutashabihRepository;
  final BackupService? backupService;

  const SettingsScreen({
    super.key,
    this.settingsRepository,
    this.mistakeRepository,
    this.mutashabihRepository,
    this.backupService,
  });

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final SettingsRepository _settingsRepo;
  late final BackupService _backupService;

  String _viewMode = 'mushaf';
  MushafThemeMode _themeMode = MushafThemeMode.parchment;
  double _fontSize = 24.0;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _settingsRepo = widget.settingsRepository ?? SettingsRepository();
    _backupService = widget.backupService ?? BackupService();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final results = await Future.wait([
        _settingsRepo.getSessionViewMode(),
        _settingsRepo.getMushafThemeMode(),
        _settingsRepo.getMushafFontSize(),
      ]);
      if (!mounted) return;
      setState(() {
        final mode = results[0] as String;
        _viewMode = SettingsRepository.normalizeSessionViewMode(mode);
        _themeMode = results[1] as MushafThemeMode;
        _fontSize = (results[2] as double).clamp(18.0, 34.0).toDouble();
      });
    } catch (_) {
      // Keep default preferences if DB is not available yet.
    }
  }

  Future<void> _setViewMode(String mode) async {
    if (_viewMode == mode) return;
    setState(() => _viewMode = mode);
    try {
      await _settingsRepo.setSessionViewMode(mode);
    } catch (_) {}
  }

  Future<void> _setThemeMode(MushafThemeMode mode) async {
    if (_themeMode == mode) return;
    setState(() => _themeMode = mode);
    try {
      await _settingsRepo.setMushafThemeMode(mode);
    } catch (_) {}
  }

  Future<void> _persistFontSize(double value) async {
    final clamped = value.clamp(18.0, 34.0).toDouble();
    setState(() => _fontSize = clamped);
    try {
      await _settingsRepo.setMushafFontSize(clamped);
    } catch (_) {}
  }

  Future<void> _resetMistakes() async {
    try {
      if (widget.mistakeRepository != null) {
        await widget.mistakeRepository!.clearAllMistakes();
      }
      await ref.read(mistakesProvider.notifier).clearAllMistakes();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم مسح جميع الأخطاء بنجاح')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر مسح الأخطاء: $e')),
      );
    }
  }

  Future<void> _resetMutashabihat() async {
    try {
      if (widget.mutashabihRepository != null) {
        await widget.mutashabihRepository!.clearAllGroups();
      }
      await ref.read(mutashabihatProvider.notifier).clearAllGroups();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم مسح جميع المتشابهات بنجاح')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر مسح المتشابهات: $e')),
      );
    }
  }

  Future<void> _exportBackup() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final path = await _backupService.exportJsonBackup();
      if (!mounted) return;
      setState(() => _exporting = false);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppDesign.surface,
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppDesign.emerald),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تم حفظ النسخة الاحتياطية',
                  style: AppTypography.arabicTitle(
                    color: AppDesign.gold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تم تصدير البيانات بصيغة JSON إلى المسار التالي:',
                style: AppTypography.arabicBody(
                  color: AppDesign.textPrimary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppDesign.bgDeep,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppDesign.glassBorder),
                ),
                child: SelectableText(
                  path,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: path));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم نسخ المسار')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: Text(
                'نسخ المسار',
                style: AppTypography.arabicBody(
                  color: AppDesign.gold,
                  fontSize: 14,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'حسناً',
                style: AppTypography.arabicBody(
                  color: AppDesign.bgDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير النسخة الاحتياطية: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'الإعدادات',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDesign.space16),
        children: [
          _sectionHeader('تفضيلات القراءة', Icons.menu_book_rounded),
          const SizedBox(height: 10),
          _buildReadingPreferencesCard(),
          const SizedBox(height: AppDesign.space24),
          _sectionHeader('إدارة البيانات والنسخ الاحتياطي', Icons.storage_rounded),
          const SizedBox(height: 10),
          _buildTile(
            icon: Icons.backup_rounded,
            color: AppDesign.gold,
            title: 'تصدير نسخة احتياطية',
            subtitle: 'حفظ الجلسات والأخطاء والملاحظات والمتشابهات بصيغة JSON',
            trailing: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppDesign.gold,
                    ),
                  )
                : const Icon(
                    Icons.arrow_forward_ios,
                    color: AppDesign.textSecondary,
                    size: 16,
                  ),
            onTap: _exporting ? null : _exportBackup,
          ),
          _buildTile(
            icon: Icons.delete_forever_rounded,
            color: AppDesign.danger,
            title: 'إعادة ضبط جميع الأخطاء',
            subtitle: 'حذف سجل الأخطاء المتراكمة بالكامل',
            onTap: () => _showConfirmDialog(
              title: 'إعادة ضبط جميع الأخطاء',
              message:
                  'هل أنت متأكد من حذف جميع الأخطاء المسجلة نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
              onConfirm: _resetMistakes,
            ),
          ),
          _buildTile(
            icon: Icons.delete_outline_rounded,
            color: AppDesign.warning,
            title: 'إعادة ضبط المتشابهات',
            subtitle: 'حذف جميع مجموعات المتشابهات ومواضعها',
            onTap: () => _showConfirmDialog(
              title: 'إعادة ضبط المتشابهات',
              message:
                  'هل أنت متأكد من حذف جميع مجموعات المتشابهات نهائياً؟ لا يمكن التراجع عن هذا الإجراء.',
              onConfirm: _resetMutashabihat,
            ),
          ),
          const SizedBox(height: AppDesign.space24),
          _sectionHeader('عن التطبيق', Icons.info_outline_rounded),
          const SizedBox(height: 10),
          _buildAboutCard(),
          const SizedBox(height: AppDesign.space16),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppDesign.gold, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: AppTypography.arabicSubtitle(
              color: AppDesign.gold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadingPreferencesCard() {
    final previewPalette = AppDesign.mushafPalette(_themeMode);
    final isFullPage = _viewMode == SettingsRepository.viewModeFullPage;

    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppDesign.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'طريقة العرض الافتراضية',
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppDesign.bgDeep.withValues(alpha: 0.7),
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
          Text(
            'نمط المصحف الافتراضي',
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _themeOption(MushafThemeMode.parchment),
              const SizedBox(width: 8),
              _themeOption(MushafThemeMode.night),
              const SizedBox(width: 8),
              _themeOption(MushafThemeMode.amoled),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'حجم خط المصحف',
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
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
                      : () => _persistFontSize(_fontSize - 1),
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
                        : (val) => setState(() => _fontSize = val),
                    onChangeEnd: isFullPage ? null : _persistFontSize,
                  ),
                ),
                IconButton(
                  onPressed: isFullPage || _fontSize >= 34
                      ? null
                      : () => _persistFontSize(_fontSize + 1),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  color: AppDesign.gold,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: AppDesign.fastDuration,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: previewPalette.background,
              borderRadius: BorderRadius.circular(AppDesign.radius14),
              border: Border.all(color: previewPalette.border, width: 1.1),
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
        ],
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
          onTap: () => _setViewMode(mode),
          child: AnimatedContainer(
            duration: AppDesign.microDuration,
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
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
                    fontSize: 12,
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

  Widget _themeOption(MushafThemeMode mode) {
    final palette = AppDesign.mushafPalette(mode);
    final selected = _themeMode == mode;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _setThemeMode(mode),
          child: AnimatedContainer(
            duration: AppDesign.microDuration,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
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
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  mode.labelAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(
                    color: selected
                        ? (mode == MushafThemeMode.parchment
                            ? const Color(0xFF6B4C0E)
                            : AppDesign.gold)
                        : palette.secondaryText,
                    fontSize: 11.5,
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

  Widget _buildTile({
    required IconData icon,
    required Color color,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDesign.space12),
      decoration: BoxDecoration(
        color: AppDesign.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppDesign.radius14),
        border: Border.all(color: AppDesign.glassBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppDesign.radius10),
            ),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: AppTypography.arabicBody(
              color: AppDesign.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 12.5,
                  ),
                )
              : null,
          trailing: trailing ??
              const Icon(
                Icons.arrow_forward_ios,
                color: AppDesign.textSecondary,
                size: 16,
              ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppDesign.space16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppDesign.goldSoft,
              borderRadius: BorderRadius.circular(AppDesign.radius14),
              border: Border.all(color: AppDesign.goldBorder),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: AppDesign.gold,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'رفيق السرد',
                      style: AppTypography.arabicTitle(
                        color: AppDesign.gold,
                        fontSize: 19,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesign.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppDesign.goldBorder),
                      ),
                      child: Text(
                        'الإصدار 1.0.0',
                        style: AppTypography.caption(
                          color: AppDesign.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'مساعد ذكي لتتبع جلسات السرد وأخطاء الحفظ والمتشابهات مع اختبارات مخصصة لتثبيت القرآن الكريم.',
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog({
    required String title,
    required String message,
    required Future<void> Function() onConfirm,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          title,
          style: AppTypography.arabicTitle(
            color: AppDesign.danger,
            fontSize: 18,
          ),
        ),
        content: Text(
          message,
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(color: AppDesign.textSecondary),
            ),
          ),
          AnimatedButton(
            backgroundColor: AppDesign.danger.withValues(alpha: 0.2),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            onPressed: () async {
              Navigator.pop(ctx);
              await onConfirm();
            },
            child: Text(
              'تأكيد',
              style: AppTypography.arabicBody(
                color: AppDesign.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
