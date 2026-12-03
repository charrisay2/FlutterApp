/// A quick note. Notes can be pinned and optionally linked to a project.
class Note {
  const Note({
    required this.id,
    required this.title,
    this.content = '',
    this.pinned = false,
    this.colorValue = 0xFFFFEAA7,
    this.projectId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final bool pinned;
  final int colorValue;
  final String? projectId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({
    String? title,
    String? content,
    bool? pinned,
    int? colorValue,
    String? projectId,
    bool clearProject = false,
    DateTime? updatedAt,
  }) => Note(
    id: id,
    title: title ?? this.title,
    content: content ?? this.content,
    pinned: pinned ?? this.pinned,
    colorValue: colorValue ?? this.colorValue,
    projectId: clearProject ? null : (projectId ?? this.projectId),
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'pinned': pinned,
    'colorValue': colorValue,
    'projectId': projectId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    content: json['content'] as String? ?? '',
    pinned: json['pinned'] as bool? ?? false,
    colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFFFFEAA7,
    projectId: json['projectId'] as String?,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );
}
