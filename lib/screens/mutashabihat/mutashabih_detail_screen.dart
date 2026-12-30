import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/premium_card.dart';
import 'add_mutashabih_screen.dart';

class MutashabihDetailScreen extends ConsumerStatefulWidget {
  final MutashabihGroupData group;
  final QuranRepository? quranRepository;

  const MutashabihDetailScreen({
    super.key,
    required this.group,
    this.quranRepository,
  });

  @override
  ConsumerState<MutashabihDetailScreen> createState() =>
      _MutashabihDetailScreenState();
}

class _MutashabihDetailScreenState
    extends ConsumerState<MutashabihDetailScreen> {
  late final QuranRepository _quranRepo;
  List<Ayah>? _fetchedAyat;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _quranRepo = widget.quranRepository ?? QuranRepository();
    if (widget.group.ayat.isEmpty && widget.group.ayahIds.isNotEmpty) {
      _loadAyat(widget.group.ayahIds);
    }
  }

  Future<void> _loadAyat(List<int> ayahIds) async {
    setState(() => _loading = true);
    final loaded = <Ayah>[];
    for (final id in ayahIds) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah != null) loaded.add(ayah);
    }
    if (!mounted) return;
    setState(() {
      _fetchedAyat = loaded;
      _loading = false;
    });
  }

  MutashabihGroupData _resolveCurrentGroup(MutashabihatState state) {
    for (final g in state.groups) {
      if (g.id == widget.group.id) return g;
    }
    return widget.group;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mutashabihatProvider);
    final currentGroup = _resolveCurrentGroup(state);
    final ayat = currentGroup.ayat.isNotEmpty
        ? currentGroup.ayat
        : (_fetchedAyat ?? const <Ayah>[]);

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          currentGroup.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'تعديل المجموعة',
            icon: const Icon(Icons.edit_outlined, color: AppDesign.gold),
            onPressed: () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddMutashabihScreen(
                    existingGroup: currentGroup,
                    quranRepository: widget.quranRepository,
                  ),
                ),
              );
              if (updated == true && mounted) {
                final refreshed =
                    _resolveCurrentGroup(ref.read(mutashabihatProvider));
                if (refreshed.ayat.isEmpty && refreshed.ayahIds.isNotEmpty) {
                  _loadAyat(refreshed.ayahIds);
                }
              }
            },
          ),
        ],
      ),
      body: _loading && ayat.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppDesign.gold),
            )
          : ListView(
              padding: const EdgeInsets.all(AppDesign.space16),
              children: [
                if (currentGroup.hasNote) ...[
                  Container(
                    padding: const EdgeInsets.all(AppDesign.space16),
                    decoration: BoxDecoration(
                      color: AppDesign.goldSoft,
                      borderRadius: BorderRadius.circular(AppDesign.radius16),
                      border: Border.all(
                        color: AppDesign.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_rounded,
                              color: AppDesign.gold,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'الضابط / الرابط',
                              style: AppTypography.arabicSubtitle(
                                color: AppDesign.gold,
                                fontSize: 15.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentGroup.note!.trim(),
                          style: AppTypography.arabicBody(
                            color: AppDesign.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesign.space16),
                ],
                if (ayat.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ayat.map((ayah) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppDesign.surfaceElevated,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppDesign.glassBorder),
                        ),
                        child: Text(
                          '${ayah.soraName} • ${ayah.ayaNo}',
                          style: AppTypography.caption(
                            color: AppDesign.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppDesign.space16),
                ],
                if (ayat.isEmpty)
                  PremiumCard(
                    margin: EdgeInsets.zero,
                    child: Text(
                      'لا توجد آيات محفوظة في هذه المجموعة',
                      textAlign: TextAlign.center,
                      style: AppTypography.arabicBody(
                        color: AppDesign.textSecondary,
                      ),
                    ),
                  )
                else
                  for (final ayah in ayat)
                    PremiumCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppDesign.goldSoft,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: AppDesign.goldBorder),
                                ),
                                child: Text(
                                  QuranHelpers.formatSurahTitle(ayah.soraName),
                                  style: AppTypography.caption(
                                    color: AppDesign.gold,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _metaBadge('آية ${ayah.ayaNo}'),
                              _metaBadge('صفحة ${ayah.page}'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${QuranHelpers.cleanAyahText(ayah.ayaText)}${QuranHelpers.formatAyahEndMarker(ayah.ayaNo)}',
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                            style: AppTypography.quranAyah(
                              color: AppDesign.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
    );
  }

  Widget _metaBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppDesign.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesign.glassBorder),
      ),
      child: Text(
        label,
        style: AppTypography.caption(
          color: AppDesign.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
