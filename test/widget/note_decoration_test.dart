import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/domain/models/note.dart';
import 'package:taskflow/domain/models/note_sticker.dart';
import 'package:taskflow/presentation/common/sticker_view.dart';

/// Smallest valid PNG, used to prove the data-URI path really decodes.
const String _onePixelPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQ'
    'DwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

Note _note({String? stickerId, String? imageData}) => Note(
  id: 'n-1',
  title: 'Ghi chú',
  stickerId: stickerId,
  imageData: imageData,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 2),
);

void main() {
  group('Note decoration model', () {
    test('round-trips sticker and photo through JSON', () {
      final original = _note(
        stickerId: 'cat',
        imageData: 'data:image/png;base64,$_onePixelPng',
      );

      final restored = Note.fromJson(original.toJson());

      expect(restored.stickerId, 'cat');
      expect(restored.hasSticker, isTrue);
      expect(restored.sticker!.emoji, '🐱');
      expect(restored.hasImage, isTrue);
      expect(restored.isRemoteImage, isFalse);
      expect(restored.isDecorated, isTrue);
    });

    test('clearSticker and clearImage strip the decoration', () {
      final decorated = _note(stickerId: 'heart', imageData: 'https://x/y.png');

      final cleaned = decorated.copyWith(
        clearSticker: true,
        clearImage: true,
      );

      expect(cleaned.stickerId, isNull);
      expect(cleaned.imageData, isNull);
      expect(cleaned.isDecorated, isFalse);
    });

    test('unknown sticker ids render nothing instead of throwing', () {
      final note = _note(stickerId: 'not-a-real-sticker');
      expect(note.hasSticker, isFalse);
      expect(stickerById('not-a-real-sticker'), isNull);
      expect(stickerById(null), isNull);
    });

    test('every catalogue id is unique and resolvable', () {
      final ids = noteStickers.map((s) => s.id).toSet();
      expect(ids.length, noteStickers.length);
      for (final sticker in noteStickers) {
        expect(stickerById(sticker.id), same(sticker));
        expect(sticker.emoji, isNotEmpty);
      }
    });
  });

  group('StickerView', () {
    testWidgets('renders the sticker emoji', (tester) async {
      await tester.pumpWidget(_host(StickerView(sticker: noteStickers.first)));

      expect(find.text(noteStickers.first.emoji), findsOneWidget);
    });
  });

  group('NoteImageView', () {
    testWidgets('decodes a base64 data URI into a memory image', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            height: 80,
            child: NoteImageView(
              source: 'data:image/png;base64,$_onePixelPng',
              height: 80,
            ),
          ),
        ),
      );
      await tester.pump();

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<MemoryImage>());
    });

    testWidgets('shows a placeholder for a broken payload', (tester) async {
      await tester.pumpWidget(
        _host(const NoteImageView(source: 'data:image/png;base64,!!!!')),
      );
      await tester.pump();

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    });
  });

  group('StickerSelector', () {
    testWidgets('tapping the selected sticker clears it', (tester) async {
      String? selected = 'heart';
      await tester.pumpWidget(
        _host(
          StickerSelector(
            selectedId: 'heart',
            onSelect: (id) => selected = id,
          ),
        ),
      );

      await tester.tap(find.text('💖'));
      expect(selected, isNull);

      await tester.tap(find.text('🌸'));
      expect(selected, 'blossom');
    });
  });
}
