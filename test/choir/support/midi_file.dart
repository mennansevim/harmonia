import 'dart:convert';

List<int> _u32(int v) => [v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255];

List<int> _vlq(int v) {
  final out = [v & 0x7F];
  for (var r = v >> 7; r > 0; r >>= 7) {
    out.insert(0, r & 0x7F | 0x80);
  }
  return out;
}

List<int> _chunk(String tag, List<int> body) => [
  ...ascii.encode(tag),
  ..._u32(body.length),
  ...body,
];

/// A track of notes as (key, length in quarters), one after the other.
List<int> _track(String name, List<(int, int)> notes) => _chunk('MTrk', [
  0,
  0xFF,
  0x03,
  name.length,
  ...ascii.encode(name),
  for (final (key, quarters) in notes) ...[
    0,
    0x90,
    key,
    90,
    ..._vlq(quarters * 480),
    0x80,
    key,
    0,
  ],
  0,
  0xFF,
  0x2F,
  0,
]);

/// [bars] bars of 4/4 at 120 bpm. The soprano holds one note through bars
/// 2 and 3 and sings one note a bar elsewhere; the alto sings quarters.
List<int> fourBarSatb({int bars = 4}) => [
  ..._chunk('MThd', [0, 1, 0, 3, 480 >> 8, 480 & 255]),
  ..._chunk('MTrk', [0, 0xFF, 0x58, 4, 4, 2, 24, 8, 0, 0xFF, 0x2F, 0]),
  ..._track('Soprano', [
    (72, 4),
    (74, 8),
    for (var b = 3; b < bars; b++) (72 + b % 3, 4),
  ]),
  ..._track('Alto', [for (var q = 0; q < bars * 4; q++) (60 + q % 5, 1)]),
];
