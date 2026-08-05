class Mistake {
  final int ayahId;
  final int recitationCount;
  final int examCount;

  const Mistake({
    required this.ayahId,
    required this.recitationCount,
    required this.examCount,
  });

  int get totalErrors => recitationCount + examCount;

  factory Mistake.fromMap(Map<String, dynamic> map) {
    return Mistake(
      ayahId: map['ayah_id'] as int,
      recitationCount: map['recitation_count'] as int,
      examCount: map['exam_count'] as int,
    );
  }
}