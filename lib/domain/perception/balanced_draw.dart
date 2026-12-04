import 'dart:math' as math;

/// The answers of a [count]-item choice round, in seeded random order.
///
/// With at least as many items as options, each option comes up the same
/// number of times (±1), so always tapping one option scores at chance.
/// A round shorter than the option list asks every [fresh] option first,
/// then others drawn at random, each at most once.
List<T> drawBalanced<T>(
  List<T> options,
  int count,
  math.Random rng, {
  List<T>? fresh,
}) {
  if (options.isEmpty || count < 1) {
    throw ArgumentError('Need options and at least one item');
  }
  if (count >= options.length) {
    return [for (var i = 0; i < count; i++) options[i % options.length]]
      ..shuffle(rng);
  }
  final first = <T>[
    for (final o in fresh ?? <T>[])
      if (options.contains(o)) o,
  ]..shuffle(rng);
  final rest = <T>[
    for (final o in options)
      if (!first.contains(o)) o,
  ]..shuffle(rng);
  return [...first, ...rest].take(count).toList()..shuffle(rng);
}
