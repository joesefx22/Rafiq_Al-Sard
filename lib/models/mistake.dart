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
      ayahId: (map['ayah_id'] as num).toInt(),
      recitationCount: (map['recitation_count'] as num).toInt(),
      examCount: (map['exam_count'] as num).toInt(),
    );
  }
}

class MistakeWithAyah {
  final int ayahId;
  final int recitationCount;
  final int examCount;
  final String soraName;
  final int ayaNo;
  final String ayaText;
  final int page;
  final int jozz;
  final int? sora;

  const MistakeWithAyah({
    required this.ayahId,
    required this.recitationCount,
    required this.examCount,
    required this.soraName,
    required this.ayaNo,
    required this.ayaText,
    required this.page,
    required this.jozz,
    this.sora,
  });

  int get totalErrors => recitationCount + examCount;

  Mistake toMistake() => Mistake(
        ayahId: ayahId,
        recitationCount: recitationCount,
        examCount: examCount,
      );

  MistakeWithAyah copyWith({
    int? ayahId,
    int? recitationCount,
    int? examCount,
    String? soraName,
    int? ayaNo,
    String? ayaText,
    int? page,
    int? jozz,
    int? sora,
  }) {
    return MistakeWithAyah(
      ayahId: ayahId ?? this.ayahId,
      recitationCount: recitationCount ?? this.recitationCount,
      examCount: examCount ?? this.examCount,
      soraName: soraName ?? this.soraName,
      ayaNo: ayaNo ?? this.ayaNo,
      ayaText: ayaText ?? this.ayaText,
      page: page ?? this.page,
      jozz: jozz ?? this.jozz,
      sora: sora ?? this.sora,
    );
  }

  factory MistakeWithAyah.fromMap(Map<String, dynamic> map) {
    return MistakeWithAyah(
      ayahId: (map['ayah_id'] as num).toInt(),
      recitationCount: (map['recitation_count'] as num).toInt(),
      examCount: (map['exam_count'] as num).toInt(),
      soraName: (map['sora_name'] as String?) ?? '',
      ayaNo: (map['aya_no'] as num?)?.toInt() ?? 0,
      ayaText: (map['aya_text'] as String?) ?? '',
      page: (map['page'] as num?)?.toInt() ?? 1,
      jozz: (map['jozz'] as num?)?.toInt() ?? 1,
      sora: (map['sora'] as num?)?.toInt(),
    );
  }
}