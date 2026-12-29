import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../engine/ai.dart';
import '../engine/board.dart';
import '../engine/cube.dart';
import '../engine/move_gen.dart';
import '../engine/net.dart';

/// What the engine thought of a turn after it was played.
typedef TurnReview = ({double error, double luck, bool hadChoice});

/// Answers the questions the game asks the engine.
///
/// The engine is only ever given the position and the roll already on the
/// table, never the dice seed.
abstract class AiService {
  Future<List<Step>> choose(
    Variant variant,
    Int8List board,
    int d1,
    int d2,
    AiLevel level,
  );

  Future<List<Step>> hint(Variant variant, Int8List board, int d1, int d2);

  Future<CubeAdvice> cube(Variant variant, Int8List board, CubeContext context);

  /// Win probability for the side about to roll.
  Future<double> winChance(Variant variant, Int8List board);

  Future<TurnReview> review(
    Variant variant,
    Int8List before,
    int d1,
    int d2,
    Int8List after,
  );

  void dispose() {}
}

/// Runs on the calling isolate. Used by tests and inside the worker.
class LocalAi extends AiService {
  LocalAi(Map<Variant, Net> nets, {Random? random})
    : _engines = {
        for (final e in nets.entries) e.key: AiEngine(e.key, e.value),
      },
      _random = random ?? Random();

  final Map<Variant, AiEngine> _engines;
  final Random _random;

  @override
  Future<List<Step>> choose(v, board, d1, d2, level) async =>
      _engines[v]!.choose(board, d1, d2, level, _random).steps;

  @override
  Future<List<Step>> hint(v, board, d1, d2) async =>
      _engines[v]!.rank(board, d1, d2, lookAhead: true).first.steps;

  @override
  Future<CubeAdvice> cube(v, board, context) async =>
      _engines[v]!.cubeAdvice(board, context);

  @override
  Future<double> winChance(v, board) async => _engines[v]!.outlook(board)[oWin];

  @override
  Future<TurnReview> review(v, before, d1, d2, after) async {
    final engine = _engines[v]!;
    final plays = engine.rank(before, d1, d2, lookAhead: true);
    final key = after.join(',');
    final mine = plays.firstWhere(
      (p) => p.board.join(',') == key,
      orElse: () => plays.first,
    );
    return (
      error: max(0.0, plays.first.equity - mine.equity),
      luck: engine.bestWithRoll(before, d1, d2) - engine.averageRoll(before),
      hadChoice: plays.length > 1,
    );
  }
}

/// Keeps the engine on its own isolate so animation never stutters.
class IsolateAi extends AiService {
  IsolateAi._(this._isolate, this._port, this._replies) {
    _replies.listen((m) {
      final (id, result) = m as (int, Object);
      _waiting.remove(id)?.complete(result);
    });
  }

  final Isolate _isolate;
  final SendPort _port;
  final Stream<dynamic> _replies;
  final Map<int, Completer<Object>> _waiting = {};
  int _nextId = 0;

  static Future<IsolateAi> start() async {
    final weights = {
      for (final v in Variant.values)
        v: Uint8List.sublistView(await rootBundle.load('assets/ai/${v.name}.bin')),
    };
    final receive = ReceivePort();
    final isolate = await Isolate.spawn(_run, (receive.sendPort, weights));
    final messages = receive.asBroadcastStream();
    final port = await messages.first as SendPort;
    return IsolateAi._(isolate, port, messages);
  }

  static void _run((SendPort, Map<Variant, Uint8List>) args) {
    final (reply, weights) = args;
    final ai = LocalAi({
      for (final e in weights.entries) e.key: Net.fromBytes(e.value),
    });
    final receive = ReceivePort();
    reply.send(receive.sendPort);
    receive.listen((m) async {
      final (id, ask) = m as (int, Future<Object> Function(AiService));
      reply.send((id, await ask(ai)));
    });
  }

  Future<T> _ask<T extends Object>(Future<T> Function(AiService) question) {
    final id = _nextId++;
    final done = _waiting[id] = Completer<Object>();
    _port.send((id, question));
    return done.future.then((r) => r as T);
  }

  // Each closure is built in a static helper so that it captures only plain
  // data, never this object, and can therefore be sent to the worker.
  static Future<T> Function(AiService) _q<T>(
    Future<T> Function(AiService) f,
  ) => f;

  static Future<List<Step>> Function(AiService) _choose(
    Variant v, Int8List b, int d1, int d2, AiLevel l,
  ) => _q((ai) => ai.choose(v, b, d1, d2, l));

  static Future<List<Step>> Function(AiService) _hint(
    Variant v, Int8List b, int d1, int d2,
  ) => _q((ai) => ai.hint(v, b, d1, d2));

  static Future<CubeAdvice> Function(AiService) _cube(
    Variant v, Int8List b, CubeContext c,
  ) => _q((ai) => ai.cube(v, b, c));

  static Future<double> Function(AiService) _win(Variant v, Int8List b) =>
      _q((ai) => ai.winChance(v, b));

  static Future<TurnReview> Function(AiService) _review(
    Variant v, Int8List b, int d1, int d2, Int8List after,
  ) => _q((ai) => ai.review(v, b, d1, d2, after));

  @override
  Future<List<Step>> choose(v, board, d1, d2, level) =>
      _ask(_choose(v, board, d1, d2, level));

  @override
  Future<List<Step>> hint(v, board, d1, d2) => _ask(_hint(v, board, d1, d2));

  @override
  Future<CubeAdvice> cube(v, board, context) => _ask(_cube(v, board, context));

  @override
  Future<double> winChance(v, board) => _ask(_win(v, board));

  @override
  Future<TurnReview> review(v, before, d1, d2, after) =>
      _ask(_review(v, before, d1, d2, after));

  @override
  void dispose() => _isolate.kill();
}
