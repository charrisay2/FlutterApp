import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../domain/models/note_sticker.dart';

/// Renders a note sticker as a die-cut, slightly tilted badge: white rim,
/// pastel glow, big emoji. No assets, so it looks the same on web and mobile.
class StickerView extends StatelessWidget {
  const StickerView({
    super.key,
    required this.sticker,
    this.size = 48,
    this.rotation,
  });

  final NoteSticker sticker;
  final double size;

  /// Overrides the sticker's own tilt (used for the "pop" animation).
  final double? rotation;

  @override
  Widget build(BuildContext context) {
    final tint = Color(sticker.tint);
    final rim = size * 0.07;

    return Transform.rotate(
      angle: rotation ?? sticker.tilt,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Colors.white, tint.withValues(alpha: 0.75)],
            stops: const [0.42, 1],
            radius: 0.85,
          ),
          border: Border.all(color: Colors.white, width: rim),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B1B2F).withValues(alpha: 0.22),
              blurRadius: size * 0.2,
              offset: Offset(0, size * 0.08),
            ),
            BoxShadow(
              color: tint.withValues(alpha: 0.55),
              blurRadius: size * 0.34,
              spreadRadius: -size * 0.05,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Padding(
          // Emoji glyphs sit slightly low in most fonts; nudge them up.
          padding: EdgeInsets.only(bottom: size * 0.02),
          child: Text(
            sticker.emoji,
            style: TextStyle(fontSize: size * 0.46, height: 1),
          ),
        ),
      ),
    );
  }
}

/// Horizontal picker used inside the note editor.
class StickerSelector extends StatelessWidget {
  const StickerSelector({
    super.key,
    required this.selectedId,
    required this.onSelect,
  });

  final String? selectedId;

  /// Called with the tapped sticker id, or `null` when re-tapping the current
  /// one (which removes it).
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final sticker in noteStickers)
          _StickerChip(
            sticker: sticker,
            selected: sticker.id == selectedId,
            onTap: () => onSelect(sticker.id == selectedId ? null : sticker.id),
          ),
        if (selectedId != null)
          Tooltip(
            message: MaterialLocalizations.of(context).deleteButtonTooltip,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => onSelect(null),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StickerChip extends StatelessWidget {
  const _StickerChip({
    required this.sticker,
    required this.selected,
    required this.onTap,
  });

  final NoteSticker sticker;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: sticker.emoji,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutBack,
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(sticker.tint).withValues(alpha: selected ? 0.9 : 0.35),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.onSurface
                  : Colors.transparent,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            sticker.emoji,
            style: const TextStyle(fontSize: 19, height: 1),
          ),
        ),
      ),
    );
  }
}

/// Renders a note's photo, accepting either a base64 data URI or a URL.
class NoteImageView extends StatelessWidget {
  const NoteImageView({
    super.key,
    required this.source,
    this.height = 140,
    this.borderRadius = 12,
  });

  final String source;
  final double height;
  final double borderRadius;

  static final Map<String, Uint8List> _decoded = {};

  static Uint8List? _bytesOf(String value) {
    if (!value.startsWith('data:')) return null;
    return _decoded.putIfAbsent(value, () {
      try {
        final comma = value.indexOf(',');
        if (comma < 0) return Uint8List(0);
        return base64Decode(value.substring(comma + 1));
      } catch (_) {
        return Uint8List(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(height: height);

    Widget image;
    if (source.startsWith('http')) {
      image = Image.network(
        source,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
      );
    } else {
      final bytes = _bytesOf(source);
      if (bytes == null || bytes.isEmpty) {
        return placeholder;
      }
      image = Image.memory(
        bytes,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: height,
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 22,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// White "polaroid" frame used when a photo sits on a coloured note card.
class PolaroidFrame extends StatelessWidget {
  const PolaroidFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B1B2F).withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
