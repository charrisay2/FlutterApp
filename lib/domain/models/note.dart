import 'note_sticker.dart';

/// A quick note. Notes can be pinned, optionally linked to a project, and
/// decorated with a sticker and/or a photo.
class Note {
  const Note({
    required this.id,
    required this.title,
    this.content = '',
    this.pinned = false,
    this.colorValue = 0xFFFFEAA7,
    this.projectId,
    this.stickerId,
    this.imageData,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final bool pinned;
  final int colorValue;
  final String? projectId;

  /// Key into [noteStickers].
  final String? stickerId;

  /// Either a `data:image/...;base64,...` payload (photo picked on the device)
  /// or an `https://` URL. Kept as one field so a note is a single document.
  final String? imageData;

  final DateTime createdAt;
  final DateTime updatedAt;

  NoteSticker? get sticker => stickerById(stickerId);

  bool get hasSticker => sticker != null;

  bool get hasImage => imageData != null && imageData!.isNotEmpty;

  bool get isRemoteImage => hasImage && imageData!.startsWith('http');

  /// True when the note has something visual, used for list badges.
  bool get isDecorated => hasSticker || hasImage;

  Note copyWith({
    String? title,
    String? content,
    bool? pinned,
    int? colorValue,
    String? projectId,
    bool clearProject = false,
    String? stickerId,
    bool clearSticker = false,
    String? imageData,
    bool clearImage = false,
    DateTime? updatedAt,
  }) => Note(
    id: id,
    title: title ?? this.title,
    content: content ?? this.content,
    pinned: pinned ?? this.pinned,
    colorValue: colorValue ?? this.colorValue,
    projectId: clearProject ? null : (projectId ?? this.projectId),
    stickerId: clearSticker ? null : (stickerId ?? this.stickerId),
    imageData: clearImage ? null : (imageData ?? this.imageData),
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
    'stickerId': stickerId,
    'imageData': imageData,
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
    stickerId: json['stickerId'] as String?,
    imageData: json['imageData'] as String?,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
  );
}
