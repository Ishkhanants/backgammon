import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';

class CheckerPaint {
  const CheckerPaint(this.base, this.edge, this.label);

  final Color base;
  final Color edge;

  /// Readable on [base], for stack counts.
  final Color label;
}

class BoardTheme {
  const BoardTheme(
    this.id, {
    required this.pointA,
    required this.pointB,
    required this.light,
    required this.dark,
    this.winsToUnlock = 0,
  });

  final String id;
  final Color pointA;
  final Color pointB;
  final CheckerPaint light;
  final CheckerPaint dark;
  final int winsToUnlock;

  static const _ivory = CheckerPaint(
    Color(0xFFF1E4CB),
    Color(0xFFB79F7A),
    Color(0xFF3A2A1C),
  );
  static const _label = Color(0xFFF3E7D3);

  static const all = [
    BoardTheme(
      'walnut',
      pointA: Color(0xFF5A2E1C),
      pointB: Color(0xFFF0DDB8),
      light: _ivory,
      dark: CheckerPaint(Color(0xFF3B2A25), Color(0xFF140C0A), _label),
    ),
    BoardTheme(
      'emerald',
      pointA: Color(0xFF0F3527),
      pointB: Color(0xFFDCC9A0),
      light: _ivory,
      dark: CheckerPaint(Color(0xFF8E2A22), Color(0xFF45100D), _label),
    ),
    BoardTheme(
      'carpet',
      pointA: Color(0xFF22324F),
      pointB: Color(0xFFEFDDBB),
      light: _ivory,
      dark: CheckerPaint(Color(0xFF2C4066), Color(0xFF131D33), _label),
      winsToUnlock: 10,
    ),
    BoardTheme(
      'tuff',
      pointA: Color(0xFF4A4146),
      pointB: Color(0xFFF7E6D8),
      light: CheckerPaint(Color(0xFFF6F1EA), Color(0xFFB9AEA4), Color(0xFF3A3336)),
      dark: CheckerPaint(Color(0xFF353238), Color(0xFF121014), _label),
      winsToUnlock: 25,
    ),
    BoardTheme(
      'midnight',
      pointA: Color(0xFF5E7FA8),
      pointB: Color(0xFF101A2B),
      light: CheckerPaint(Color(0xFFE8ECF1), Color(0xFF93A2B5), Color(0xFF1C2838)),
      dark: CheckerPaint(Color(0xFFBE7F3A), Color(0xFF5F3913), Color(0xFF24150A)),
      winsToUnlock: 50,
    ),
  ];

  static BoardTheme byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => all.first);

  String name(L l) => switch (id) {
    'emerald' => l.boardEmerald,
    'carpet' => l.boardCarpet,
    'tuff' => l.boardTuff,
    'midnight' => l.boardMidnight,
    _ => l.boardWalnut,
  };
}

/// Decoded textures for one theme.
class BoardArt {
  const BoardArt(this.frame, this.field);

  final ui.Image frame;
  final ui.Image field;

  static final Map<String, Future<BoardArt>> _cache = {};

  static Future<BoardArt> load(BoardTheme t) => _cache[t.id] ??= () async {
    final images = await Future.wait([
      _decode('assets/board/${t.id}_frame.webp'),
      _decode('assets/board/${t.id}_field.webp'),
    ]);
    return BoardArt(images[0], images[1]);
  }();

  static Future<ui.Image> _decode(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
    return (await codec.getNextFrame()).image;
  }
}
