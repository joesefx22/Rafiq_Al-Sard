class Note {
  final int ayahId;
  final String content;
  final DateTime updatedAt;

  const Note({
    required this.ayahId,
    required this.content,
    required this.updatedAt,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      ayahId: (map['ayah_id'] as num).toInt(),
      content: map['content'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

class NoteWithAyah {
  final int ayahId;
  final String content;
  final DateTime updatedAt;
  final String soraName;
  final int ayaNo;
  final String ayaText;
  final int page;
  final int jozz;
  final int? sora;

  const NoteWithAyah({
    required this.ayahId,
    required this.content,
    required this.updatedAt,
    required this.soraName,
    required this.ayaNo,
    required this.ayaText,
    required this.page,
    required this.jozz,
    this.sora,
  });

  Note toNote() => Note(
        ayahId: ayahId,
        content: content,
        updatedAt: updatedAt,
      );

  NoteWithAyah copyWith({
    int? ayahId,
    String? content,
    DateTime? updatedAt,
    String? soraName,
    int? ayaNo,
    String? ayaText,
    int? page,
    int? jozz,
    int? sora,
  }) {
    return NoteWithAyah(
      ayahId: ayahId ?? this.ayahId,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      soraName: soraName ?? this.soraName,
      ayaNo: ayaNo ?? this.ayaNo,
      ayaText: ayaText ?? this.ayaText,
      page: page ?? this.page,
      jozz: jozz ?? this.jozz,
      sora: sora ?? this.sora,
    );
  }

  factory NoteWithAyah.fromMap(Map<String, dynamic> map) {
    return NoteWithAyah(
      ayahId: (map['ayah_id'] as num).toInt(),
      content: (map['content'] as String?) ?? '',
      updatedAt: DateTime.parse(map['updated_at'] as String),
      soraName: (map['sora_name'] as String?) ?? '',
      ayaNo: (map['aya_no'] as num?)?.toInt() ?? 0,
      ayaText: (map['aya_text'] as String?) ?? '',
      page: (map['page'] as num?)?.toInt() ?? 1,
      jozz: (map['jozz'] as num?)?.toInt() ?? 1,
      sora: (map['sora'] as num?)?.toInt(),
    );
  }
}