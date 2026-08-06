import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../providers/mutashabih_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../widgets/premium_card.dart';

class MutashabihDetailScreen extends ConsumerStatefulWidget {
  final MutashabihGroupData group;
  const MutashabihDetailScreen({super.key, required this.group});

  @override
  ConsumerState<MutashabihDetailScreen> createState() => _MutashabihDetailScreenState();
}

class _MutashabihDetailScreenState extends ConsumerState<MutashabihDetailScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  List<String> ayatTexts = [];

  @override
  void initState() {
    super.initState();
    _loadAyat();
  }

  Future<void> _loadAyat() async {
    final texts = <String>[];
    for (final id in widget.group.ayahIds) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah != null) texts.add('${ayah.ayaText} ۝ ${ayah.ayaNo}');
    }
    setState(() => ayatTexts = texts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('مجموعة ${widget.group.id}', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ayatTexts.isEmpty
          ? Center(child: CircularProgressIndicator(color: AppDesign.gold))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ayatTexts.length,
              itemBuilder: (context, index) => PremiumCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: Text(ayatTexts[index], textAlign: TextAlign.right,
                    style: AppTypography.quranAyah(color: AppDesign.textPrimary)),
              ),
            ),
    );
  }
}