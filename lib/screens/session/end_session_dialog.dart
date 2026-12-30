import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../models/session.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../utils/calculations.dart';
import '../../utils/duration_formatter.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/search_dropdown.dart';

class EndSessionDialog extends ConsumerStatefulWidget {
  final int startPage;
  final int currentPage;
  final List<int> mistakes;
  final Duration duration;
  final DateTime? startedAt;

  const EndSessionDialog({
    super.key,
    required this.startPage,
    required this.currentPage,
    required this.mistakes,
    required this.duration,
    this.startedAt,
  });

  @override
  ConsumerState<EndSessionDialog> createState() => _EndSessionDialogState();
}

class _EndSessionDialogState extends ConsumerState<EndSessionDialog> {
  final QuranRepository _quranRepo = QuranRepository();
  final SessionRepository _sessionRepo = SessionRepository();
  final SettingsRepository _settingsRepo = SettingsRepository();

  List<Map<String, dynamic>> surahs = [];
  Map<String, dynamic>? selectedSurah;
  List<Map<String, dynamic>> ayahs = [];
  Map<String, dynamic>? selectedAyah;
  bool loadingInitial = true;
  bool loadingAyahs = false;
  bool saving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final results = await Future.wait([
        _quranRepo.getAllSurahs(),
        _quranRepo.getPage(widget.currentPage),
      ]);
      final surahList = results[0] as List<Map<String, dynamic>>;
      final pageAyat = results[1] as List<Ayah>;

      Map<String, dynamic>? preselectedSurah;
      List<Map<String, dynamic>> preselectedAyahList = [];
      Map<String, dynamic>? preselectedAyah;

      if (pageAyat.isNotEmpty) {
        final lastAyah = pageAyat.last;
        for (final s in surahList) {
          if ((s['sora'] as num).toInt() == lastAyah.sora) {
            preselectedSurah = s;
            break;
          }
        }
        if (preselectedSurah != null) {
          final fullAyat = await _quranRepo.getAyatOfSoraFull(lastAyah.sora);
          preselectedAyahList = fullAyat
              .map(
                (a) => {
                  'aya_no': a.ayaNo,
                  'id': a.id,
                  'page': a.page,
                  'text': a.ayaText,
                },
              )
              .toList();
          for (final a in preselectedAyahList) {
            if ((a['id'] as num).toInt() == lastAyah.id) {
              preselectedAyah = a;
              break;
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          surahs = surahList;
          selectedSurah = preselectedSurah;
          ayahs = preselectedAyahList;
          selectedAyah = preselectedAyah;
          loadingInitial = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loadingInitial = false;
          errorMessage = 'فشل تحميل السور';
        });
      }
    }
  }

  Future<void> _loadAyahs(int sora) async {
    setState(() {
      loadingAyahs = true;
      ayahs = [];
      selectedAyah = null;
    });
    try {
      final list = await _quranRepo.getAyatOfSoraFull(sora);
      if (mounted) {
        setState(() {
          ayahs = list
              .map(
                (a) => {
                  'aya_no': a.ayaNo,
                  'id': a.id,
                  'page': a.page,
                  'text': a.ayaText,
                },
              )
              .toList();
          loadingAyahs = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loadingAyahs = false;
          errorMessage = 'فشل تحميل الآيات';
        });
      }
    }
  }

  Future<void> _saveSession() async {
    if (selectedSurah == null || selectedAyah == null || saving) return;
    setState(() {
      saving = true;
      errorMessage = null;
    });

    try {
      final endPage = (selectedAyah!['page'] as num).toInt();
      if (endPage < widget.startPage) {
        setState(() {
          saving = false;
          errorMessage = 'لا يمكن إنهاء الجلسة في صفحة سابقة لصفحة البداية';
        });
        return;
      }

      final endedAt = DateTime.now();
      final startedAt = widget.startedAt ?? endedAt.subtract(widget.duration);
      final durationSeconds = widget.duration.inSeconds;
      final pagesCount = Calculations.pagesCount(endPage, widget.startPage);
      final jozzCount = Calculations.jozzCount(pagesCount);
      final minutesPerJozz =
          Calculations.minutesPerJozz(durationSeconds, jozzCount);

      final session = Session(
        startedAt: startedAt,
        endedAt: endedAt,
        startPage: widget.startPage,
        endPage: endPage,
        endSora: (selectedSurah!['sora'] as num).toInt(),
        endAyah: (selectedAyah!['aya_no'] as num).toInt(),
        durationSeconds: durationSeconds,
        pagesCount: pagesCount,
        jozzCount: jozzCount,
        minutesPerJozz: minutesPerJozz,
        mistakesCount: widget.mistakes.length,
      );

      final sessionId = await _sessionRepo.createSession(session);
      for (final ayahId in widget.mistakes) {
        await _sessionRepo.addMistakeToSession(
          sessionId: sessionId,
          ayahId: ayahId,
        );
      }

      final endAyahId = (selectedAyah!['id'] as num).toInt();
      await _settingsRepo.saveLastPage(endPage);
      await _settingsRepo.saveLastAyahId(endAyahId);
      if (endAyahId == 6236) {
        await _settingsRepo.saveLastPage(1);
        await _settingsRepo.saveLastAyahId(1);
        await _settingsRepo.incrementKhatma();
      }

      final savedSession = Session(
        id: sessionId,
        startedAt: session.startedAt,
        endedAt: session.endedAt,
        startPage: session.startPage,
        endPage: session.endPage,
        endSora: session.endSora,
        endAyah: session.endAyah,
        durationSeconds: session.durationSeconds,
        pagesCount: session.pagesCount,
        jozzCount: session.jozzCount,
        minutesPerJozz: session.minutesPerJozz,
        mistakesCount: session.mistakesCount,
      );

      if (mounted) {
        Navigator.pop<Session?>(context, savedSession);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          errorMessage = 'فشل حفظ الجلسة';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Row(
          children: [
            const Icon(Icons.flag_circle_rounded, color: AppDesign.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'إنهاء الجلسة',
                style: AppTypography.arabicTitle(color: AppDesign.gold),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Quick session stats strip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppDesign.surfaceLight,
                  borderRadius: BorderRadius.circular(AppDesign.radius12),
                  border: Border.all(
                    color: AppDesign.gold.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _quickStat(
                      'البداية',
                      AppTypography.toArabicDigits(widget.startPage),
                    ),
                    _quickStat(
                      'الأخطاء',
                      AppTypography.toArabicDigits(widget.mistakes.length),
                      color: widget.mistakes.isEmpty
                          ? AppDesign.emerald
                          : AppDesign.danger,
                    ),
                    _quickStat(
                      'المدة',
                      DurationFormatter.format(widget.duration),
                      isTime: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (loadingInitial)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(color: AppDesign.gold),
                  ),
                )
              else ...[
                Text(
                  'موضع التوقف (تم تحديد آخر آية تلقائياً ويمكنك تعديلها)',
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 10),
                SearchDropdown<Map<String, dynamic>>(
                  hint: 'اختر السورة الأخيرة',
                  items: surahs,
                  selectedItem: selectedSurah,
                  itemAsString: (item) => item['sora_name'] as String,
                  compareFn: (a, b) => a['sora'] == b['sora'],
                  onChanged: (value) {
                    setState(() {
                      selectedSurah = value;
                      errorMessage = null;
                    });
                    if (value != null) {
                      _loadAyahs((value['sora'] as num).toInt());
                    }
                  },
                ),
                const SizedBox(height: 14),
                if (ayahs.isNotEmpty)
                  SearchDropdown<Map<String, dynamic>>(
                    hint: 'اختر الآية الأخيرة',
                    items: ayahs,
                    selectedItem: selectedAyah,
                    itemAsString: (item) {
                      final ayaNo = (item['aya_no'] as num).toInt();
                      final cleaned =
                          QuranHelpers.cleanAyahText(item['text'] as String);
                      return '${AppTypography.toArabicDigits(ayaNo)} ﴿ ${_truncateText(cleaned, 28)}';
                    },
                    compareFn: (a, b) => a['id'] == b['id'],
                    onChanged: (value) {
                      setState(() {
                        selectedAyah = value;
                        errorMessage = null;
                      });
                    },
                  )
                else if (loadingAyahs || selectedSurah != null)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(color: AppDesign.gold),
                    ),
                  ),
              ],
              if (selectedAyah != null) ...[
                const SizedBox(height: 16),
                _calculationPreview(),
              ],
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    errorMessage!,
                    style: AppTypography.caption(
                      color: AppDesign.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop<Session?>(context, null),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(color: AppDesign.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: (selectedSurah != null && selectedAyah != null && !saving)
                ? _saveSession
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesign.gold,
              foregroundColor: AppDesign.bgDeep,
            ),
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppDesign.bgDeep,
                    ),
                  )
                : Text(
                    'حفظ وإنهاء',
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

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  Widget _quickStat(
    String label,
    String value, {
    Color? color,
    bool isTime = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTypography.numberMedium(
            color: color ?? AppDesign.gold,
            fontSize: isTime ? 15 : 19,
          ).copyWith(
            fontFeatures: isTime ? const [FontFeature.tabularFigures()] : null,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  Widget _calculationPreview() {
    final endPage = (selectedAyah!['page'] as num).toInt();
    final pagesCount = Calculations.pagesCount(endPage, widget.startPage);
    final jozzCount = Calculations.jozzCount(pagesCount);
    final minutesPerJozz =
        Calculations.minutesPerJozz(widget.duration.inSeconds, jozzCount);

    final isValidRange = endPage >= widget.startPage;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppDesign.surfaceLight,
        borderRadius: BorderRadius.circular(AppDesign.radius12),
        border: Border.all(
          color: (isValidRange ? AppDesign.gold : AppDesign.danger)
              .withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Text(
            'ملخص الجلسة',
            style: AppTypography.arabicBody(
              color: isValidRange ? AppDesign.gold : AppDesign.danger,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _previewRow('الصفحات', '${widget.startPage} → $endPage'),
          _previewRow('عدد الصفحات', isValidRange ? '$pagesCount' : '—'),
          _previewRow(
            'عدد الأجزاء',
            isValidRange ? jozzCount.toStringAsFixed(2) : '—',
          ),
          _previewRow(
            'الوتيرة',
            isValidRange ? '${minutesPerJozz.toStringAsFixed(1)} د/جزء' : '—',
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.caption(color: AppDesign.textSecondary),
          ),
          Text(
            value,
            style: AppTypography.arabicBody(
              color: AppDesign.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}