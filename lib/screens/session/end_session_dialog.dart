import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../widgets/search_dropdown.dart';
import '../../utils/calculations.dart';
import 'session_summary_screen.dart';

class EndSessionDialog extends ConsumerStatefulWidget {
  final int startPage;
  final List<int> mistakes;
  final Duration duration;

  const EndSessionDialog({
    super.key,
    required this.startPage,
    required this.mistakes,
    required this.duration,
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
  bool saving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final list = await _quranRepo.getAllSurahs();
      if (mounted) setState(() => surahs = list);
    } catch (e) {
      if (mounted) setState(() => errorMessage = 'فشل تحميل السور');
    }
  }

  Future<void> _loadAyahs(int sora) async {
    try {
      final list = await _quranRepo.getAyatOfSoraFull(sora);
      if (mounted) {
        setState(() {
          ayahs = list.map((a) => {
            'aya_no': a.ayaNo,
            'id': a.id,
            'page': a.page,
            'text': a.ayaText,
          }).toList();
          selectedAyah = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => errorMessage = 'فشل تحميل الآيات');
    }
  }

  Future<void> _saveSession() async {
    if (selectedSurah == null || selectedAyah == null) return;
    setState(() { saving = true; errorMessage = null; });

    try {
      final endPage = selectedAyah!['page'] as int;
      if (endPage < widget.startPage) {
        setState(() {
          saving = false;
          errorMessage = 'لا يمكن إنهاء الجلسة في صفحة سابقة لصفحة البداية';
        });
        return;
      }

      final pagesCount = Calculations.pagesCount(endPage, widget.startPage);
      final jozzCount = Calculations.jozzCount(pagesCount);
      final minutesPerJozz = Calculations.minutesPerJozz(widget.duration.inSeconds, jozzCount);

      final session = Session(
        startedAt: DateTime.now().subtract(widget.duration),
        endedAt: DateTime.now(),
        startPage: widget.startPage,
        endPage: endPage,
        endSora: selectedSurah!['sora'] as int,
        endAyah: selectedAyah!['aya_no'] as int,
        durationSeconds: widget.duration.inSeconds,
        pagesCount: pagesCount,
        jozzCount: jozzCount,
        minutesPerJozz: minutesPerJozz,
        mistakesCount: widget.mistakes.length,
      );

      final sessionId = await _sessionRepo.createSession(session);
      for (final ayahId in widget.mistakes) {
        await _sessionRepo.addMistakeToSession(sessionId: sessionId, ayahId: ayahId);
      }

      await _settingsRepo.saveLastPage(endPage);
      await _settingsRepo.saveLastAyahId(selectedAyah!['id'] as int);
      if ((selectedAyah!['id'] as int) == 6236) {
        await _settingsRepo.saveLastPage(1);
        await _settingsRepo.saveLastAyahId(1);
        await _settingsRepo.incrementKhatma();
      }

      if (mounted) {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => SessionSummaryScreen(session: session)));
      }
    } catch (e) {
      if (mounted) setState(() { saving = false; errorMessage = 'فشل حفظ الجلسة'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppDesign.surface,
      title: Row(
        children: [
          Icon(Icons.flag_circle, color: AppDesign.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text('إنهاء الجلسة', style: AppTypography.arabicTitle(color: AppDesign.gold), textAlign: TextAlign.right),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesign.surfaceLight,
                borderRadius: BorderRadius.circular(AppDesign.radius12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _quickStat('صفحة البداية', '${widget.startPage}'),
                  _quickStat('الأخطاء', '${widget.mistakes.length}'),
                  _quickStat('المدة', '${widget.duration.inMinutes} د'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SearchDropdown<Map<String, dynamic>>(
              hint: 'اختر السورة الأخيرة',
              items: surahs,
              selectedItem: selectedSurah,
              itemAsString: (item) => item['sora_name'] as String,
              compareFn: (a, b) => a['sora'] == b['sora'],
              onChanged: (value) {
                setState(() { selectedSurah = value; errorMessage = null; });
                if (value != null) _loadAyahs(value['sora'] as int);
              },
            ),
            const SizedBox(height: 16),
            if (ayahs.isNotEmpty)
              SearchDropdown<Map<String, dynamic>>(
                hint: 'اختر الآية الأخيرة',
                items: ayahs,
                selectedItem: selectedAyah,
                itemAsString: (item) => '${item['aya_no']} ۝ ${_truncateText(item['text'] as String, 30)}',
                compareFn: (a, b) => a['id'] == b['id'],
                onChanged: (value) {
                  setState(() { selectedAyah = value; errorMessage = null; });
                },
              )
            else if (selectedSurah != null)
              const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
            if (selectedAyah != null) ...[
              const SizedBox(height: 16),
              _calculationPreview(),
            ],
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(errorMessage!, style: TextStyle(color: AppDesign.danger), textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: Text('إلغاء', style: AppTypography.arabicBody(color: AppDesign.textSecondary)),
        ),
        ElevatedButton(
          onPressed: (selectedSurah != null && selectedAyah != null && !saving) ? _saveSession : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppDesign.gold,
          ),
          child: saving
              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppDesign.bgDeep))
              : Text('حفظ وإنهاء', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
        ),
      ],
    );
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  Widget _quickStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: AppTypography.numberMedium(color: AppDesign.gold)),
        Text(label, style: AppTypography.caption(color: AppDesign.textSecondary)),
      ],
    );
  }

  Widget _calculationPreview() {
    final endPage = selectedAyah!['page'] as int;
    final pagesCount = Calculations.pagesCount(endPage, widget.startPage);
    final jozzCount = Calculations.jozzCount(pagesCount);
    final minutesPerJozz = Calculations.minutesPerJozz(widget.duration.inSeconds, jozzCount);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppDesign.surfaceLight,
        borderRadius: BorderRadius.circular(AppDesign.radius12),
        border: Border.all(color: AppDesign.gold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text('إحصاءات متوقعة', style: AppTypography.arabicBody(color: AppDesign.gold)),
          const SizedBox(height: 8),
          _previewRow('عدد الصفحات', '$pagesCount'),
          _previewRow('عدد الأجزاء', jozzCount.toStringAsFixed(2)),
          _previewRow('الوقت لكل جزء', '${minutesPerJozz.toStringAsFixed(1)} دقيقة'),
          _previewRow('صفحة البداية', '${widget.startPage}'),
          _previewRow('صفحة النهاية', '$endPage'),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
          Text(label, style: AppTypography.caption(color: AppDesign.textSecondary)),
        ],
      ),
    );
  }
}