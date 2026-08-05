import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../widgets/dropdown_field.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import 'mutashabih_result_screen.dart';

class MutashabihExamScreen extends ConsumerStatefulWidget {
  const MutashabihExamScreen({super.key});

  @override
  ConsumerState<MutashabihExamScreen> createState() => _MutashabihExamScreenState();
}

class _MutashabihExamScreenState extends ConsumerState<MutashabihExamScreen> {
  List<int> selectedSoras = [];

  @override
  void initState() {
    super.initState();
    _resetForCurrent();
  }

  void _resetForCurrent() {
    final state = ref.read(mutashabihatProvider);
    final current = state.examItems.isNotEmpty && state.currentExamIndex < state.examItems.length
        ? state.examItems[state.currentExamIndex]
        : null;
    if (current != null) {
      selectedSoras = List.filled(current.group.ayahIds.length, 0);
    }
  }

  void _submit() {
    final notifier = ref.read(mutashabihatProvider.notifier);
    notifier.submitAnswer(selectedSoras.where((s) => s > 0).toList());
    if (ref.read(mutashabihatProvider).examFinished) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MutashabihResultScreen()));
    } else {
      _resetForCurrent();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mutashabihatProvider);
    if (!state.examActive || state.currentExamIndex >= state.examItems.length) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentItem = state.examItems[state.currentExamIndex];
    final group = currentItem.group;

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('السؤال ${state.currentExamIndex + 1} / ${state.examItems.length}', style: AppTypography.arabicBody()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('اختر السور التي وردت فيها هذه المتشابهة:', style: AppTypography.arabicTitle(color: AppColors.primaryAccent)),
            const SizedBox(height: 12),
            FutureBuilder<String>(
              future: _getAyahText(group.ayahIds.first),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return PremiumCard(
                    margin: EdgeInsets.zero,
                    child: Text(snapshot.data!, textAlign: TextAlign.right, style: AppTypography.quranAyah()),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: group.ayahIds.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text('الموضع ${index + 1}', style: AppTypography.caption()),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SuraDropdown(
                            selectedSora: selectedSoras[index],
                            onChanged: (sora) {
                              setState(() => selectedSoras[index] = sora);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            AnimatedButton(
              backgroundColor: AppColors.primaryAccent,
              onPressed: _submit,
              child: Text('تسليم', style: AppTypography.arabicBody(color: Colors.white)),
            ),
            TextButton(
              onPressed: () {
                ref.read(mutashabihatProvider.notifier).finishExam();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MutashabihResultScreen()));
              },
              child: Text('إنهاء الاختبار', style: AppTypography.arabicBody(color: AppColors.mutedText)),
            ),
          ],
        ),
      ),
    );
  }

  Future<String> _getAyahText(int ayahId) async {
    final ayah = await QuranRepository().getAyah(ayahId);
    return ayah?.ayaText ?? '';
  }
}

class _SuraDropdown extends StatelessWidget {
  final int selectedSora;
  final Function(int) onChanged;

  const _SuraDropdown({required this.selectedSora, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: QuranRepository().getAllSurahs(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 40, child: Center(child: CircularProgressIndicator()));
        final surahs = snapshot.data!;
        return DropdownField<Map<String, dynamic>>(
          hint: 'اختر السورة',
          items: surahs,
          value: surahs.firstWhere((s) => s['sora'] == selectedSora, orElse: () => surahs.first),
          itemAsString: (item) => item['sora_name'],
          onChanged: (val) {
            if (val != null) onChanged(val['sora']);
          },
        );
      },
    );
  }
}