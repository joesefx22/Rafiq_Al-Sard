import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/search_dropdown.dart';

class AddMutashabihScreen extends ConsumerStatefulWidget {
  final MutashabihGroupData? existingGroup;
  final QuranRepository? quranRepository;

  const AddMutashabihScreen({
    super.key,
    this.existingGroup,
    this.quranRepository,
  });

  @override
  ConsumerState<AddMutashabihScreen> createState() =>
      _AddMutashabihScreenState();
}

class _AddMutashabihScreenState extends ConsumerState<AddMutashabihScreen> {
  static const int _minSlots = 2;
  static const int _maxSlots = 20;

  late final QuranRepository _quranRepo;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  int numberOfSlots = _minSlots;
  List<Map<String, dynamic>> surahs = [];
  List<Map<String, dynamic>?> selectedSurahs = [];
  List<Map<String, dynamic>?> selectedAyahs = [];
  final Map<int, List<Map<String, dynamic>>> _surahAyahsCache = {};
  final Set<int> _loadingSurahs = {};
  bool loading = true;
  bool saving = false;

  bool get _isEditing => widget.existingGroup != null;

  @override
  void initState() {
    super.initState();
    _quranRepo = widget.quranRepository ?? QuranRepository();
    _titleController = TextEditingController(
      text: widget.existingGroup?.title ?? '',
    );
    _noteController = TextEditingController(
      text: widget.existingGroup?.note ?? '',
    );
    _initData();
  }

  Map<String, dynamic> _ayahToMap(Ayah a) {
    return {
      'aya_no': a.ayaNo,
      'id': a.id,
      'sora': a.sora,
      'sora_name': a.soraName,
      'text': QuranHelpers.cleanAyahText(a.ayaText),
    };
  }

  Future<void> _initData() async {
    try {
      final loadedSurahs = await _quranRepo.getAllSurahs();
      surahs = loadedSurahs;

      final existing = widget.existingGroup;
      if (existing != null && existing.ayahIds.isNotEmpty) {
        final initialCount =
            existing.ayahIds.length.clamp(_minSlots, _maxSlots).toInt();
        numberOfSlots = initialCount;
        selectedSurahs = List<Map<String, dynamic>?>.generate(
          numberOfSlots,
          (_) => null,
        );
        selectedAyahs = List<Map<String, dynamic>?>.generate(
          numberOfSlots,
          (_) => null,
        );

        final resolvedAyat = <Ayah?>[];
        if (existing.ayat.length == existing.ayahIds.length &&
            existing.ayat.isNotEmpty) {
          resolvedAyat.addAll(existing.ayat);
        } else {
          for (final id in existing.ayahIds) {
            resolvedAyat.add(await _quranRepo.getAyah(id));
          }
        }

        final surahsToLoad = <int>{};
        for (int i = 0; i < numberOfSlots && i < resolvedAyat.length; i++) {
          final ayah = resolvedAyat[i];
          if (ayah == null) continue;
          final surahMatch = _findSurahMap(ayah.sora);
          if (surahMatch != null) {
            selectedSurahs[i] = surahMatch;
            surahsToLoad.add(ayah.sora);
          }
          selectedAyahs[i] = _ayahToMap(ayah);
        }

        for (final sora in surahsToLoad) {
          await _loadSurahAyahs(sora);
          final cached = _surahAyahsCache[sora];
          if (cached != null) {
            for (int i = 0; i < numberOfSlots; i++) {
              final current = selectedAyahs[i];
              if (current != null && current['sora'] == sora) {
                for (final item in cached) {
                  if (item['id'] == current['id']) {
                    selectedAyahs[i] = item;
                    break;
                  }
                }
              }
            }
          }
        }
      } else {
        numberOfSlots = _minSlots;
        selectedSurahs = List<Map<String, dynamic>?>.generate(
          numberOfSlots,
          (_) => null,
        );
        selectedAyahs = List<Map<String, dynamic>?>.generate(
          numberOfSlots,
          (_) => null,
        );
      }
    } catch (_) {
      selectedSurahs = List<Map<String, dynamic>?>.generate(
        numberOfSlots,
        (_) => null,
      );
      selectedAyahs = List<Map<String, dynamic>?>.generate(
        numberOfSlots,
        (_) => null,
      );
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Map<String, dynamic>? _findSurahMap(int sora) {
    for (final s in surahs) {
      if (s['sora'] == sora) return s;
    }
    return null;
  }

  Future<void> _loadSurahAyahs(int sora) async {
    if (_surahAyahsCache.containsKey(sora)) return;
    final ayat = await _quranRepo.getAyatOfSoraFull(sora);
    _surahAyahsCache[sora] = ayat.map(_ayahToMap).toList();
  }

  Future<void> _ensureSurahAyahsLoaded(int sora) async {
    if (_surahAyahsCache.containsKey(sora) || _loadingSurahs.contains(sora)) {
      return;
    }
    setState(() => _loadingSurahs.add(sora));
    try {
      await _loadSurahAyahs(sora);
    } finally {
      if (mounted) {
        setState(() => _loadingSurahs.remove(sora));
      }
    }
  }

  void _updateSlots(int newCount) {
    final clamped = newCount.clamp(_minSlots, _maxSlots).toInt();
    if (clamped == numberOfSlots) return;
    setState(() {
      if (clamped > selectedSurahs.length) {
        for (int i = selectedSurahs.length; i < clamped; i++) {
          selectedSurahs.add(null);
          selectedAyahs.add(null);
        }
      } else if (clamped < selectedSurahs.length) {
        selectedSurahs = selectedSurahs.sublist(0, clamped);
        selectedAyahs = selectedAyahs.sublist(0, clamped);
      }
      numberOfSlots = clamped;
    });
  }

  Future<void> _save() async {
    if (saving) return;
    if (selectedAyahs.any((a) => a == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار جميع المواضع')),
      );
      return;
    }

    setState(() => saving = true);
    final ayahIds = selectedAyahs.map((a) => a!['id'] as int).toList();
    final title = _titleController.text.trim().isEmpty
        ? null
        : _titleController.text.trim();
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();

    try {
      final notifier = ref.read(mutashabihatProvider.notifier);
      if (_isEditing) {
        await notifier.updateGroup(
          groupId: widget.existingGroup!.id,
          title: title,
          note: note,
          ayahIds: ayahIds,
        );
      } else {
        await notifier.addGroup(
          title: title,
          note: note,
          ayahIds: ayahIds,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ المتشابهة: $e')),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: AppDesign.bgDeep,
        body: Center(
          child: CircularProgressIndicator(color: AppDesign.gold),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'تعديل المتشابهة' : 'إضافة متشابهة',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  'عنوان المتشابهة (اختياري)',
                  style: AppTypography.arabicBody(
                    color: AppDesign.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  textAlign: TextAlign.right,
                  style: AppTypography.arabicBody(color: AppDesign.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'مثال: إن الذين آمنوا...',
                    hintStyle:
                        AppTypography.caption(color: AppDesign.textSecondary),
                    fillColor: AppDesign.surfaceLight,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      borderSide: const BorderSide(color: AppDesign.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'الرابط أو الضابط (اختياري)',
                  style: AppTypography.arabicBody(
                    color: AppDesign.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  textAlign: TextAlign.right,
                  minLines: 2,
                  maxLines: 3,
                  style: AppTypography.arabicBody(
                    color: AppDesign.textPrimary,
                    fontSize: 14.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'مثال: اربط أول كلمة أو ترتيب السور للتمييز بينها...',
                    hintStyle:
                        AppTypography.caption(color: AppDesign.textSecondary),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppDesign.gold,
                        size: 20,
                      ),
                    ),
                    fillColor: AppDesign.goldSoft.withValues(alpha: 0.08),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      borderSide:
                          BorderSide(color: AppDesign.gold.withValues(alpha: 0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      borderSide:
                          BorderSide(color: AppDesign.gold.withValues(alpha: 0.25)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      borderSide:
                          const BorderSide(color: AppDesign.gold, width: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PremiumCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.format_list_numbered_rtl_rounded,
                        color: AppDesign.gold,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'عدد المواضع',
                          style: AppTypography.arabicBody(
                            color: AppDesign.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _stepperButton(
                        icon: Icons.remove_rounded,
                        enabled: numberOfSlots > _minSlots,
                        onPressed: () => _updateSlots(numberOfSlots - 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          '$numberOfSlots',
                          style: AppTypography.numberMedium(
                            color: AppDesign.gold,
                          ),
                        ),
                      ),
                      _stepperButton(
                        icon: Icons.add_rounded,
                        enabled: numberOfSlots < _maxSlots,
                        onPressed: () => _updateSlots(numberOfSlots + 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (int index = 0; index < numberOfSlots; index++)
                  _buildSlotCard(index),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: AnimatedButton(
                  backgroundColor: AppDesign.gold,
                  onPressed: saving ? null : _save,
                  child: saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppDesign.bgDeep,
                            ),
                          ),
                        )
                      : Text(
                          _isEditing ? 'حفظ التعديلات' : 'حفظ',
                          textAlign: TextAlign.center,
                          style: AppTypography.arabicBody(
                            color: AppDesign.bgDeep,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: enabled ? onPressed : null,
      style: IconButton.styleFrom(
        backgroundColor: enabled
            ? AppDesign.gold.withValues(alpha: 0.16)
            : AppDesign.surfaceLight.withValues(alpha: 0.4),
        foregroundColor: enabled ? AppDesign.gold : AppDesign.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: enabled
                ? AppDesign.gold.withValues(alpha: 0.4)
                : AppDesign.glassBorder,
          ),
        ),
        minimumSize: const Size(38, 38),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(icon, size: 20),
    );
  }

  Widget _buildSlotCard(int index) {
    final selectedSurah =
        index < selectedSurahs.length ? selectedSurahs[index] : null;
    final selectedAyah =
        index < selectedAyahs.length ? selectedAyahs[index] : null;
    final soraNo = selectedSurah != null ? selectedSurah['sora'] as int : null;
    final cachedAyahs = soraNo != null ? _surahAyahsCache[soraNo] : null;
    final isLoadingAyahs =
        soraNo != null && _loadingSurahs.contains(soraNo) && cachedAyahs == null;

    return PremiumCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppDesign.goldSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'الموضع ${index + 1}',
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selectedAyah != null) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppDesign.emerald,
                  size: 16,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          SearchDropdown<Map<String, dynamic>>(
            hint: 'اختر السورة',
            items: surahs,
            itemAsString: (item) => item['sora_name'] as String,
            selectedItem: selectedSurah,
            compareFn: (a, b) => a['sora'] == b['sora'],
            onChanged: (val) {
              setState(() {
                if (index < selectedSurahs.length) {
                  selectedSurahs[index] = val;
                  selectedAyahs[index] = null;
                }
              });
              if (val != null) {
                _ensureSurahAyahsLoaded(val['sora'] as int);
              }
            },
          ),
          if (soraNo != null) ...[
            const SizedBox(height: 10),
            if (isLoadingAyahs || cachedAyahs == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppDesign.gold,
                    ),
                  ),
                ),
              )
            else
              SearchDropdown<Map<String, dynamic>>(
                hint: 'اختر الآية',
                items: cachedAyahs,
                itemAsString: (item) =>
                    '${item['aya_no']} ۝ ${item['text']}',
                selectedItem: selectedAyah,
                compareFn: (a, b) => a['id'] == b['id'],
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    if (index < selectedAyahs.length) {
                      selectedAyahs[index] = val;
                    }
                  });
                },
              ),
          ],
        ],
      ),
    );
  }
}
