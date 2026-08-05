import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../repositories/quran_repository.dart';
import '../../providers/mutashabih_provider.dart';
import '../../widgets/search_dropdown.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';

class AddMutashabihScreen extends ConsumerStatefulWidget {
  const AddMutashabihScreen({super.key});

  @override
  ConsumerState<AddMutashabihScreen> createState() => _AddMutashabihScreenState();
}

class _AddMutashabihScreenState extends ConsumerState<AddMutashabihScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  int numberOfSlots = 2;
  List<Map<String, dynamic>> surahs = [];
  List<Map<String, dynamic>?> selectedSurahs = [];
  List<Map<String, dynamic>?> selectedAyahs = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    surahs = await _quranRepo.getAllSurahs();
    selectedSurahs = List.filled(numberOfSlots, null);
    selectedAyahs = List.filled(numberOfSlots, null);
    setState(() => loading = false);
  }

  void _updateSlots(int newCount) {
    setState(() {
      numberOfSlots = newCount;
      selectedSurahs = List.filled(newCount, null);
      selectedAyahs = List.filled(newCount, null);
    });
  }

  Future<void> _save() async {
    if (selectedAyahs.any((a) => a == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار جميع المواضع')),
      );
      return;
    }
    final ayahIds = selectedAyahs.map((a) => a!['id'] as int).toList();
    await ref.read(mutashabihatProvider.notifier).addGroup(ayahIds: ayahIds);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(title: Text('إضافة متشابهة', style: AppTypography.arabicTitle())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('عدد المواضع: ', style: AppTypography.arabicBody()),
                Expanded(
                  child: Slider(
                    value: numberOfSlots.toDouble(),
                    min: 2,
                    max: 10,
                    divisions: 8,
                    activeColor: AppColors.primaryAccent,
                    label: numberOfSlots.toString(),
                    onChanged: (val) => _updateSlots(val.toInt()),
                  ),
                ),
                Text('$numberOfSlots', style: AppTypography.numberMedium(color: AppColors.goldAccent)),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: numberOfSlots,
                itemBuilder: (context, index) {
                  return PremiumCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('الموضع ${index + 1}', style: AppTypography.caption(color: AppColors.mutedText)),
                        const SizedBox(height: 8),
                        SearchDropdown<Map<String, dynamic>>(
                          hint: 'اختر السورة',
                          items: surahs,
                          itemAsString: (item) => item['sora_name'],
                          selectedItem: selectedSurahs[index],
                          onChanged: (val) {
                            setState(() {
                              selectedSurahs[index] = val;
                              selectedAyahs[index] = null;
                            });
                          },
                        ),
                        if (selectedSurahs[index] != null) ...[
                          const SizedBox(height: 8),
                          _AyahDropdown(
                            sora: selectedSurahs[index]!['sora'],
                            onSelected: (ayah) {
                              setState(() => selectedAyahs[index] = ayah);
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            AnimatedButton(
              backgroundColor: AppColors.primaryAccent,
              onPressed: _save,
              child: Text('حفظ', style: AppTypography.arabicBody(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahDropdown extends StatelessWidget {
  final int sora;
  final void Function(Map<String, dynamic>) onSelected;

  const _AyahDropdown({required this.sora, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchAyahs(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final ayahs = snapshot.data!;
        return SearchDropdown<Map<String, dynamic>>(
          hint: 'اختر الآية',
          items: ayahs,
          itemAsString: (item) => '${item['aya_no']} - ${item['text']}',
          selectedItem: null,
          onChanged: (val) {
            if (val != null) onSelected(val);
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _fetchAyahs() async {
    final repo = QuranRepository();
    final ayat = await repo.getAyatOfSoraFull(sora);
    return ayat.map((a) => {'aya_no': a.ayaNo, 'id': a.id, 'text': a.ayaText}).toList();
  }
}