import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/search_dropdown.dart';
import 'mutashabih_result_screen.dart';

class MutashabihExamScreen extends ConsumerStatefulWidget {
  final QuranRepository? quranRepository;

  const MutashabihExamScreen({
    super.key,
    this.quranRepository,
  });

  @override
  ConsumerState<MutashabihExamScreen> createState() =>
      _MutashabihExamScreenState();
}

class _MutashabihExamScreenState extends ConsumerState<MutashabihExamScreen> {
  late final QuranRepository _quranRepo;
  List<Map<String, dynamic>> _surahs = [];
  bool _loadingSurahs = true;
  final Map<int, String> _ayahTextCache = {};
  final Set<int> _loadingAyahIds = {};
  List<int?> _selectedSoras = [];

  @override
  void initState() {
    super.initState();
    _quranRepo = widget.quranRepository ?? QuranRepository();
    _loadSurahs();
    _resetForCurrent();
  }

  Future<void> _loadSurahs() async {
    try {
      final surahs = await _quranRepo.getAllSurahs();
      if (!mounted) return;
      setState(() {
        _surahs = surahs;
        _loadingSurahs = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSurahs = false);
    }
  }

  void _resetForCurrent() {
    final state = ref.read(mutashabihatProvider);
    final current = state.examItems.isNotEmpty &&
            state.currentExamIndex < state.examItems.length
        ? state.examItems[state.currentExamIndex]
        : null;
    if (current != null) {
      _selectedSoras = List<int?>.generate(
        current.group.ayahIds.length,
        (_) => null,
      );
      if (current.group.ayat.isNotEmpty) {
        final firstAyah = current.group.ayat.first;
        _ayahTextCache[firstAyah.id] =
            QuranHelpers.cleanAyahText(firstAyah.ayaText);
      } else if (current.group.ayahIds.isNotEmpty) {
        _ensureAyahTextLoaded(current.group.ayahIds.first);
      }
    } else {
      _selectedSoras = [];
    }
  }

  Future<void> _ensureAyahTextLoaded(int ayahId) async {
    if (_ayahTextCache.containsKey(ayahId) || _loadingAyahIds.contains(ayahId)) {
      return;
    }
    _loadingAyahIds.add(ayahId);
    try {
      final ayah = await _quranRepo.getAyah(ayahId);
      if (!mounted) return;
      setState(() {
        _ayahTextCache[ayahId] =
            ayah != null ? QuranHelpers.cleanAyahText(ayah.ayaText) : '';
      });
    } finally {
      _loadingAyahIds.remove(ayahId);
    }
  }

  Map<String, dynamic>? _findSurah(int? sora) {
    if (sora == null || sora <= 0) return null;
    for (final s in _surahs) {
      if (s['sora'] == sora) return s;
    }
    return null;
  }

  String _surahNameByNumber(int sora, MutashabihGroupData group) {
    final map = _findSurah(sora);
    if (map != null) return map['sora_name'] as String;
    for (final ayah in group.ayat) {
      if (ayah.sora == sora) return ayah.soraName;
    }
    return 'سورة $sora';
  }

  Future<void> _submit() async {
    final selected = _selectedSoras.map((s) => s ?? 0).toList();
    await ref.read(mutashabihatProvider.notifier).submitAnswer(selected);
  }

  void _advance() {
    ref.read(mutashabihatProvider.notifier).nextExamQuestion();
    if (!mounted) return;
    if (ref.read(mutashabihatProvider).examFinished) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MutashabihResultScreen()),
      );
    } else {
      setState(_resetForCurrent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mutashabihatProvider);
    if (!state.examActive || state.currentExamIndex >= state.examItems.length) {
      return const Scaffold(
        backgroundColor: AppDesign.bgDeep,
        body: Center(child: CircularProgressIndicator(color: AppDesign.gold)),
      );
    }

    final currentItem = state.examItems[state.currentExamIndex];
    final group = currentItem.group;
    final submitted = currentItem.submitted;
    final isLastQuestion =
        state.currentExamIndex + 1 >= state.examItems.length;

    if (_selectedSoras.length != group.ayahIds.length) {
      _selectedSoras = List<int?>.generate(group.ayahIds.length, (_) => null);
    }

    final promptAyahId = group.ayahIds.isNotEmpty ? group.ayahIds.first : null;
    final promptText = promptAyahId != null
        ? (_ayahTextCache[promptAyahId] ??
            (group.ayat.isNotEmpty
                ? QuranHelpers.cleanAyahText(group.ayat.first.ayaText)
                : null))
        : null;
    if (promptAyahId != null && promptText == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureAyahTextLoaded(promptAyahId);
      });
    }

    final allCorrect = submitted &&
        currentItem.slotResults.isNotEmpty &&
        currentItem.slotResults.every((r) => r) &&
        currentItem.missedSoras.isEmpty;

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'السؤال ${state.currentExamIndex + 1} / ${state.examItems.length}',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (state.currentExamIndex + 1) / state.examItems.length,
            backgroundColor: AppDesign.surface,
            color: AppDesign.gold,
            minHeight: 4,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (group.title != null && group.title!.trim().isNotEmpty) ...[
                  Text(
                    group.title!.trim(),
                    style: AppTypography.arabicTitle(
                      color: AppDesign.gold,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  'اختر السور التي وردت فيها هذه المتشابهة:',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                if (promptText != null && promptText.isNotEmpty)
                  PremiumCard(
                    margin: EdgeInsets.zero,
                    child: Text(
                      promptText,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.quranAyah(
                        color: AppDesign.textPrimary,
                        fontSize: 22,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                if (_loadingSurahs && !submitted)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppDesign.gold),
                    ),
                  )
                else
                  for (int index = 0; index < group.ayahIds.length; index++)
                    _buildSlotRow(
                      index: index,
                      group: group,
                      item: currentItem,
                      submitted: submitted,
                    ),
                if (submitted) ...[
                  const SizedBox(height: 12),
                  _buildFeedbackCard(
                    allCorrect: allCorrect,
                    group: group,
                    item: currentItem,
                  ),
                  if (group.hasNote) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppDesign.goldSoft,
                        borderRadius: BorderRadius.circular(AppDesign.radius14),
                        border: Border.all(color: AppDesign.goldBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb_rounded,
                            color: AppDesign.gold,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'الضابط: ${group.note!.trim()}',
                              style: AppTypography.arabicBody(
                                color: AppDesign.gold,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedButton(
                    backgroundColor: AppDesign.gold,
                    onPressed: submitted ? _advance : _submit,
                    child: Text(
                      submitted
                          ? (isLastQuestion ? 'عرض النتيجة' : 'السؤال التالي')
                          : 'تسليم',
                      textAlign: TextAlign.center,
                      style: AppTypography.arabicBody(
                        color: AppDesign.bgDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () {
                      ref.read(mutashabihatProvider.notifier).finishExam();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MutashabihResultScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'إنهاء الاختبار',
                      style: AppTypography.arabicBody(
                        color: AppDesign.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotRow({
    required int index,
    required MutashabihGroupData group,
    required MutashabihExamItem item,
    required bool submitted,
  }) {
    if (!submitted) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            SizedBox(
              width: 68,
              child: Text(
                'الموضع ${index + 1}',
                style: AppTypography.caption(
                  color: AppDesign.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SearchDropdown<Map<String, dynamic>>(
                hint: 'اختر السورة',
                items: _surahs,
                selectedItem: _findSurah(_selectedSoras[index]),
                compareFn: (a, b) => a['sora'] == b['sora'],
                itemAsString: (s) => s['sora_name'] as String,
                onChanged: (val) {
                  setState(() {
                    _selectedSoras[index] = val?['sora'] as int?;
                  });
                },
              ),
            ),
          ],
        ),
      );
    }

    final isCorrect =
        index < item.slotResults.length ? item.slotResults[index] : false;
    final chosenSora =
        index < item.selectedSoras.length ? item.selectedSoras[index] : 0;
    final chosenLabel = chosenSora > 0
        ? _surahNameByNumber(chosenSora, group)
        : 'لم يتم الاختيار';
    final accent = isCorrect ? AppDesign.emerald : AppDesign.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDesign.radius14),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: accent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الموضع ${index + 1}',
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 12,
                  ),
                ),
                Text(
                  chosenLabel,
                  style: AppTypography.arabicBody(
                    color: AppDesign.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            isCorrect ? 'صحيح' : 'خطأ',
            style: AppTypography.caption(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard({
    required bool allCorrect,
    required MutashabihGroupData group,
    required MutashabihExamItem item,
  }) {
    final accent = allCorrect ? AppDesign.emerald : AppDesign.warning;
    final correctNames = item.correctSoras
        .map((s) => _surahNameByNumber(s, group))
        .toList();
    final missedNames = item.missedSoras
        .map((s) => _surahNameByNumber(s, group))
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDesign.radius14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                allCorrect ? Icons.verified_rounded : Icons.info_outline_rounded,
                color: accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allCorrect
                      ? 'إجابة صحيحة! أحسنت'
                      : 'الإجابة الصحيحة للمواضع:',
                  style: AppTypography.arabicSubtitle(
                    color: accent,
                    fontSize: 15.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: correctNames.map((name) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppDesign.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppDesign.emerald.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  name,
                  style: AppTypography.caption(
                    color: AppDesign.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          if (!allCorrect && missedNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'المواضع الفائتة: ${missedNames.join('، ')}',
              style: AppTypography.caption(
                color: AppDesign.danger,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
