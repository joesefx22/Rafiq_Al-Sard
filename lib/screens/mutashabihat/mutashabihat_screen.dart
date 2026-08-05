import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../widgets/premium_card.dart';
import 'add_mutashabih_screen.dart';
import 'mutashabih_exam_screen.dart';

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
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('المتشابهات', style: AppTypography.arabicTitle()),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded, color: AppColors.goldAccent),
            tooltip: 'اختبار المتشابهات',
            onPressed: state.groups.isNotEmpty
                ? () {
                    ref.read(mutashabihatProvider.notifier).startExam();
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MutashabihExamScreen()));
                  }
                : null,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryAccent,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddMutashabihScreen())),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.groups.isEmpty
              ? Center(
                  child: Text('لا توجد متشابهات مضافة', style: AppTypography.caption()),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: state.groups.length,
                  itemBuilder: (context, index) {
                    final group = state.groups[index];
                    return PremiumCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('مجموعة ${group.id}', style: AppTypography.arabicBody()),
                                Text('${group.ayahIds.length} مواضع', style: AppTypography.caption()),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.singleMistakeFg),
                            onPressed: () => ref.read(mutashabihatProvider.notifier).deleteGroup(group.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}