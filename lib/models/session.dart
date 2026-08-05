class Session {
  final int? id;
  final DateTime startedAt;
  final DateTime endedAt;
  final int startPage;
  final int endPage;
  final int endSora;
  final int endAyah;
  final int durationSeconds;
  final int pagesCount;
  final double jozzCount;
  final double minutesPerJozz;
  final int mistakesCount;

  const Session({
    this.id,
    required this.startedAt,
    required this.endedAt,
    required this.startPage,
    required this.endPage,
    required this.endSora,
    required this.endAyah,
    required this.durationSeconds,
    required this.pagesCount,
    required this.jozzCount,
    required this.minutesPerJozz,
    required this.mistakesCount,
  });

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'] as int?,
      startedAt: DateTime.parse(map['started_at'] as String),
      endedAt: DateTime.parse(map['ended_at'] as String),
      startPage: map['start_page'] as int,
      endPage: map['end_page'] as int,
      endSora: map['end_sora'] as int,
      endAyah: map['end_ayah'] as int,
      durationSeconds: map['duration_seconds'] as int,
      pagesCount: map['pages_count'] as int,
      jozzCount: (map['jozz_count'] as num).toDouble(),
      minutesPerJozz: (map['minutes_per_jozz'] as num).toDouble(),
      mistakesCount: map['mistakes_count'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt.toIso8601String(),
      'start_page': startPage,
      'end_page': endPage,
      'end_sora': endSora,
      'end_ayah': endAyah,
      'duration_seconds': durationSeconds,
      'pages_count': pagesCount,
      'jozz_count': jozzCount,
      'minutes_per_jozz': minutesPerJozz,
      'mistakes_count': mistakesCount,
    };
  }
}