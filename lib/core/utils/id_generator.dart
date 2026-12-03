import 'dart:math';

/// Generates collision-resistant ids without pulling in a uuid dependency.
class IdGenerator {
  IdGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;
  int _counter = 0;

  String next([String prefix = 'id']) {
    _counter++;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final noise = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '$prefix-$stamp-$_counter-$noise';
  }
}

final IdGenerator idGenerator = IdGenerator();
