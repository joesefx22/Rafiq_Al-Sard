import '../repositories/quran_repository.dart';

class QuranHelpers {
  static final QuranRepository _repo = QuranRepository();

  static Future<String> getSoraNameByAyahId(int ayahId) async {
    final ayah = await _repo.getAyah(ayahId);
    return ayah?.soraName ?? '';
  }

  static Future<String> getAyahTextByAyahId(int ayahId) async {
    final ayah = await _repo.getAyah(ayahId);
    return ayah?.ayaText ?? '';
  }
}