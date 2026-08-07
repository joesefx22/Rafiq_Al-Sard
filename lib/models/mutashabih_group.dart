class MutashabihGroup {
  final int? id;
  final String? note;
  final String? title;
  final DateTime createdAt;

  const MutashabihGroup({
    this.id,
    this.note,
    this.title,
    required this.createdAt,
  });

  factory MutashabihGroup.fromMap(Map<String, dynamic> map) {
    return MutashabihGroup(
      id: map['id'] as int?,
      note: map['note'] as String?,
      title: map['title'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'note': note,
      'title': title,
      'created_at': createdAt.toIso8601String(),
    };
  }
}