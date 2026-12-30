import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium_card.dart';
import 'add_mutashabih_screen.dart';
import 'mutashabih_detail_screen.dart';
import 'mutashabih_exam_screen.dart';

class MutashabihatScreen extends ConsumerStatefulWidget {
  final bool embedded;
  final bool autoLoad;

  const MutashabihatScreen({
    super.key,
    this.embedded = false,
    this.autoLoad = true,
  });

  @override
  ConsumerState<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends ConsumerState<MutashabihatScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(mutashabihatProvider.notifier).loadGroups();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mutashabihatProvider);
    final content = _buildContent(state);

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'المتشابهات',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppDesign.gold,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMutashabihScreen()),
        ),
        child: const Icon(Icons.add_rounded, color: AppDesign.bgDeep),
      ),
      body: content,
    );
  }

  Widget _buildContent(MutashabihatState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }

    if (state.groups.isEmpty) {
      return const EmptyState(
        message: 'لا توجد متشابهات مضافة بعد',
        icon: Icons.compare_arrows_rounded,
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            itemCount: state.groups.length,
            itemBuilder: (context, index) {
              final group = state.groups[index];
              return _buildGroupCard(group);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 84, 16),
          child: SizedBox(
            width: double.infinity,
            child: AnimatedButton(
              backgroundColor: AppDesign.gold,
              onPressed: () {
                ref.read(mutashabihatProvider.notifier).startExam();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MutashabihExamScreen(),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.quiz_rounded,
                    color: AppDesign.bgDeep,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'اختبار المتشابهات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.arabicBody(
                        color: AppDesign.bgDeep,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupCard(MutashabihGroupData group) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MutashabihDetailScreen(group: group),
        ),
      ),
      child: PremiumCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.arabicSubtitle(
                          color: AppDesign.textPrimary,
                          fontSize: 16.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppDesign.surfaceLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppDesign.glassBorder),
                        ),
                        child: Text(
                          '${group.ayahIds.length} مواضع',
                          style: AppTypography.caption(
                            color: AppDesign.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'تعديل',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppDesign.gold,
                    size: 20,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddMutashabihScreen(existingGroup: group),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'حذف',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppDesign.danger,
                    size: 20,
                  ),
                  onPressed: () => _confirmDelete(group),
                ),
              ],
            ),
            if (group.hasNote) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppDesign.goldSoft,
                  borderRadius: BorderRadius.circular(AppDesign.radius10),
                  border: Border.all(color: AppDesign.goldBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppDesign.gold,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الضابط: ${group.note!.trim()}',
                        style: AppTypography.caption(
                          color: AppDesign.gold,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (group.ayat.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: group.ayat.map((ayah) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppDesign.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppDesign.glassBorder),
                    ),
                    child: Text(
                      '${ayah.soraName} • ${ayah.ayaNo}',
                      style: AppTypography.caption(
                        color: AppDesign.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _confirmDelete(MutashabihGroupData group) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'تأكيد الحذف',
          style: AppTypography.arabicTitle(color: AppDesign.danger),
        ),
        content: Text(
          'هل أنت متأكد من حذف «${group.displayTitle}» نهائياً؟',
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(color: AppDesign.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesign.dangerBg,
              elevation: 0,
            ),
            onPressed: () {
              ref.read(mutashabihatProvider.notifier).deleteGroup(group.id);
              Navigator.pop(ctx);
            },
            child: Text(
              'حذف',
              style: AppTypography.arabicBody(color: AppDesign.danger),
            ),
          ),
        ],
      ),
    );
  }
}
