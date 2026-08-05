import 'ayah.dart';

enum Difficulty { easy, medium, hard }

class ExamQuestion {
  final Ayah targetAyah;
  final List<Ayah> contextAyat;
  final Difficulty difficulty;

  ExamQuestion({
    required this.targetAyah,
    required this.contextAyat,
    required this.difficulty,
  });
}