import '../core/typography.dart';
import '../repositories/quran_repository.dart';

class QuranHelpers {
  static final QuranRepository _repo = QuranRepository();

  static final RegExp _diacriticsRegex =
      RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
  static final RegExp _trailingDigitsRegex =
      RegExp(r'[\s\u00A0]+[\u0660-\u06690-9]+\s*$');

  static Future<String> getSoraNameByAyahId(int ayahId) async {
    final ayah = await _repo.getAyah(ayahId);
    return ayah?.soraName ?? '';
  }

  static Future<String> getAyahTextByAyahId(int ayahId) async {
    final ayah = await _repo.getAyah(ayahId);
    return ayah?.ayaText ?? '';
  }

  /// Removes Arabic diacritics and normalizes hamza/ya/ta marbuta variants for search.
  static String normalizeArabicForSearch(String input) {
    return input
        .replaceAll(_diacriticsRegex, '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim()
        .toLowerCase();
  }

  /// Returns true if [ayaText] already begins with the Basmalah.
  static bool startsWithBasmalah(String ayaText) {
    final normalized = normalizeArabicForSearch(ayaText.trimLeft());
    return normalized.startsWith('بسم الله الرحمن الرحيم');
  }

  /// Returns true if [ayaText] already contains an ornate end-of-ayah symbol.
  static bool hasAyahEndSymbol(String ayaText) {
    return ayaText.contains('\u06DD') ||
        ayaText.contains('﴿') ||
        ayaText.contains('﴾');
  }

  /// Cleans trailing raw Arabic-Indic digits from `quran.db` so they do not
  /// duplicate the ornate end-of-ayah marker.
  static String cleanAyahText(String ayaText) {
    final trimmed = ayaText.trim();
    if (hasAyahEndSymbol(trimmed)) return trimmed;
    return trimmed.replaceFirst(_trailingDigitsRegex, '').trimRight();
  }

  /// Formats an ornate ayah end marker attached to the preceding word via NBSP.
  static String formatAyahEndMarker(int ayaNo) {
    return '\u00A0﴿${AppTypography.toArabicDigits(ayaNo)}﴾ ';
  }

  /// Ensures a surah title starts with `سورة `.
  static String formatSurahTitle(String soraName) {
    final trimmed = soraName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.startsWith('سورة') ? trimmed : 'سورة $trimmed';
  }

  /// Returns the first [count] words of [ayaText] without revealing a full
  /// multi-word verse.
  static String firstWords(String ayaText, {int count = 2}) {
    final cleaned = cleanAyahText(ayaText);
    if (cleaned.isEmpty) return '';
    final words = cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return words.first;
    final safeCount = count.clamp(1, words.length - 1).toInt();
    return '${words.take(safeCount).join(' ')} ...';
  }
}