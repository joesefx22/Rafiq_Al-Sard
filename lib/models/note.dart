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
      ayahId: map['ayah_id'] as int,
      content: map['content'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}