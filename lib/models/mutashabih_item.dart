class MutashabihItem {
  final int? id;
  final int groupId;
  final int ayahId;

  const MutashabihItem({
    this.id,
    required this.groupId,
    required this.ayahId,
  });

  factory MutashabihItem.fromMap(Map<String, dynamic> map) {
    return MutashabihItem(
      id: map['id'] as int?,
      groupId: map['group_id'] as int,
      ayahId: map['ayah_id'] as int,
    );
  }
}