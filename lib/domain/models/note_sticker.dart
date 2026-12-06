/// A decorative sticker the user can stick onto a note.
///
/// Stickers are pure data (an emoji + a pastel tint), so they need no assets,
/// render identically on web / iOS / Android, and survive a JSON round-trip.
class NoteSticker {
  const NoteSticker({
    required this.id,
    required this.emoji,
    required this.tint,
    required this.tilt,
  });

  /// Stable key persisted in `Note.stickerId`.
  final String id;
  final String emoji;

  /// ARGB pastel used for the die-cut glow behind the emoji.
  final int tint;

  /// Rotation in radians, so each sticker looks hand-placed instead of aligned.
  final double tilt;
}

/// Curated sticker set. Keep ids stable: they are stored in Firestore.
const List<NoteSticker> noteStickers = [
  NoteSticker(id: 'heart', emoji: '💖', tint: 0xFFFFC9D6, tilt: -0.10),
  NoteSticker(id: 'blossom', emoji: '🌸', tint: 0xFFFFD9E8, tilt: 0.08),
  NoteSticker(id: 'cat', emoji: '🐱', tint: 0xFFFFE0B2, tilt: -0.06),
  NoteSticker(id: 'dog', emoji: '🐶', tint: 0xFFFFE9C7, tilt: 0.10),
  NoteSticker(id: 'strawberry', emoji: '🍓', tint: 0xFFFFC1CC, tilt: -0.08),
  NoteSticker(id: 'rainbow', emoji: '🌈', tint: 0xFFD7E8FF, tilt: 0.06),
  NoteSticker(id: 'star', emoji: '⭐', tint: 0xFFFFF3B0, tilt: -0.12),
  NoteSticker(id: 'clover', emoji: '🍀', tint: 0xFFC8F7C5, tilt: 0.09),
  NoteSticker(id: 'butterfly', emoji: '🦋', tint: 0xFFD9D2FF, tilt: -0.07),
  NoteSticker(id: 'cake', emoji: '🍰', tint: 0xFFFFE1F0, tilt: 0.11),
  NoteSticker(id: 'coffee', emoji: '☕', tint: 0xFFE8D8C8, tilt: -0.05),
  NoteSticker(id: 'moon', emoji: '🌙', tint: 0xFFE0E4FF, tilt: 0.07),
  NoteSticker(id: 'ribbon', emoji: '🎀', tint: 0xFFFFD6E8, tilt: -0.11),
  NoteSticker(id: 'bear', emoji: '🐻', tint: 0xFFF1E0C8, tilt: 0.05),
  NoteSticker(id: 'lemon', emoji: '🍋', tint: 0xFFFFF6B7, tilt: -0.09),
  NoteSticker(id: 'sunflower', emoji: '🌻', tint: 0xFFFFEFC2, tilt: 0.10),
  NoteSticker(id: 'teddy', emoji: '🧸', tint: 0xFFFFE3CC, tilt: -0.06),
  NoteSticker(id: 'cherry', emoji: '🍒', tint: 0xFFFFCDD2, tilt: 0.08),
  NoteSticker(id: 'planet', emoji: '🪐', tint: 0xFFD6E4FF, tilt: -0.10),
  NoteSticker(id: 'penguin', emoji: '🐧', tint: 0xFFD9F0FF, tilt: 0.06),
];

/// `null`-safe lookup used by the UI; unknown ids simply render nothing.
NoteSticker? stickerById(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final sticker in noteStickers) {
    if (sticker.id == id) return sticker;
  }
  return null;
}
