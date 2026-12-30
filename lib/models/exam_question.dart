import 'ayah.dart';

enum Difficulty {
  easy('سهل', 'إظهار حتى ٣ آيات سابقة من نفس السورة'),
  medium('متوسط', 'إظهار الآية السابقة مباشرةً فقط'),
  hard('صعب', 'اسم السورة وأول كلمات الآية فقط');

  final String labelAr;
  final String descriptionAr;

  const Difficulty(this.labelAr, this.descriptionAr);
}

class ExamQuestion {
  final Ayah targetAyah;
  final List<Ayah> contextAyat;
  final Difficulty difficulty;

  const ExamQuestion({
    required this.targetAyah,
    required this.contextAyat,
    required this.difficulty,
  });
}
