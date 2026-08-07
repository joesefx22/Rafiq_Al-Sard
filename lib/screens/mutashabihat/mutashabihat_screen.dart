import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import 'add_mutashabih_screen.dart';
import 'mutashabih_exam_screen.dart';
import 'mutashabih_detail_screen.dart';

class MutashabihatScreen extends ConsumerStatefulWidget {
  const MutashabihatScreen({super.key});

  @override
  ConsumerState<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends ConsumerState<MutashabihatScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(mutashabihatProvider.notifier).loadGroups());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mutashabihatProvider);

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('المتشابهات', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppDesign.gold,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMutashabihScreen())),
        child: Icon(Icons.add_rounded, color: AppDesign.bgDeep),
      ),
      body: state.isLoading
          ? Center(child: CircularProgressIndicator(color: AppDesign.gold))
          : state.groups.isEmpty
              ? Center(child: Text('لا توجد متشابهات مضافة', style: AppTypography.caption(color: AppDesign.textSecondary)))
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: state.groups.length,
                        itemBuilder: (context, index) {
                          final group = state.groups[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => MutashabihDetailScreen(group: group))),
                            child: PremiumCard(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('مجموعة ${group.id}',
                                            style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
                                        Text('${group.ayahIds.length} مواضع',
                                            style: AppTypography.caption(color: AppDesign.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: AppDesign.danger),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          backgroundColor: AppDesign.surface,
                                          title: Text('تأكيد الحذف', style: AppTypography.arabicTitle(color: AppDesign.danger)),
                                          content: Text('هل أنت متأكد من حذف هذه المتشابهة نهائياً؟',
                                              style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(ctx),
                                              child: Text('إلغاء', style: AppTypography.arabicBody(color: AppDesign.textSecondary)),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: AppDesign.dangerBg),
                                              onPressed: () {
                                                ref.read(mutashabihatProvider.notifier).deleteGroup(group.id);
                                                Navigator.pop(ctx);
                                              },
                                              child: Text('حذف', style: AppTypography.arabicBody(color: AppDesign.danger)),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (state.groups.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: AnimatedButton(
                          backgroundColor: AppDesign.gold,
                          onPressed: () {
                            ref.read(mutashabihatProvider.notifier).startExam();
                            Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const MutashabihExamScreen()));
                          },
                          child: Text('اختبار المتشابهات',
                              style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
                        ),
                      ),
                  ],
                ),
    );
  }
}