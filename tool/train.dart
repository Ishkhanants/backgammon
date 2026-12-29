// Trains the position evaluator by self-play (TD learning).
//
//   dart compile exe tool/train.dart -o train.exe
//   train.exe <classic|nardy> <minutes> <workers> <out.bin> [resume.bin]
//
// Workers share one weight buffer and update it without locks.
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:backgammon/engine/board.dart';
import 'package:backgammon/engine/move_gen.dart';
import 'package:backgammon/engine/net.dart';
import 'package:ffi/ffi.dart';

const double startRate = 0.06, endRate = 0.0015;

Net shared(int address) => Net.over(
  Float32x4List.sublistView(
    Pointer<Float>.fromAddress(address).asTypedList(Net.floats),
  ),
);

Future<void> main(List<String> args) async {
  final variant = Variant.values.byName(args[0]);
  final minutes = double.parse(args[1]);
  final workers = int.parse(args[2]);
  final outFile = File(args[3]);
  final base = calloc<Uint8>(Net.floats * 4 + 16);
  final address = (base.address + 15) & ~15;
  final net = shared(address)..randomize(Random(1));
  if (args.length > 4) {
    final bytes = File(args[4]).readAsBytesSync();
    Pointer<Uint8>.fromAddress(address)
        .asTypedList(bytes.length)
        .setAll(0, bytes);
  }

  final port = ReceivePort();
  final start = DateTime.now().millisecondsSinceEpoch;
  final end = start + (minutes * 60000).round();
  for (var i = 0; i < workers; i++) {
    await Isolate.spawn(worker, (
      variant,
      address,
      start,
      end,
      i,
      port.sendPort,
      args.length > 4 ? startRate / 4 : startRate,
    ));
  }
  var games = 0, plies = 0, done = 0, nextLog = start;
  await for (final m in port) {
    if (m == null) {
      if (++done == workers) break;
      continue;
    }
    final (g, p) = m as (int, int);
    games += g;
    plies += p;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now >= nextLog) {
      nextLog = now + 30000;
      outFile.writeAsBytesSync(net.toBytes());
      final e = net.evaluate(variant, initialBoard(variant));
      stdout.writeln(
        '${((now - start) / 1000).round()}s games=$games '
        'plies/game=${(plies / games).toStringAsFixed(1)} '
        'start=${e.map((x) => x.toStringAsFixed(3)).join(' ')}',
      );
    }
  }
  port.close();
  outFile.writeAsBytesSync(net.toBytes());
  stdout.writeln('done games=$games');
}

void worker((Variant, int, int, int, int, SendPort, double) a) {
  final (variant, address, start, end, id, port, rate0) = a;
  final net = shared(address);
  final gen = MoveGen(variant);
  final rnd = Random(start + id * 7919);
  final target = Float32List(Net.outputs);
  final board = Int8List(kBoardLen), next = Int8List(kBoardLen);
  final probe = Int8List(kBoardLen);
  var now = start;
  while (now < end) {
    final t = (now - start) / (end - start);
    final rate = rate0 * pow(endRate / rate0, t);
    var plies = 0;
    for (var g = 0; g < 50; g++) {
      board.setAll(0, initialBoard(variant));
      while (true) {
        plies++;
        gen.generate(board, rnd.nextInt(6) + 1, rnd.nextInt(6) + 1);
        var best = 0;
        var bestEq = double.infinity;
        for (var i = 0; i < gen.count; i++) {
          final b = gen.boards[i];
          if (b[kOff] == kCheckers) {
            best = i;
            bestEq = -9;
            break;
          }
          if (gen.count == 1) break;
          flipInto(b, probe);
          final eq = equityOf(net.evaluate(variant, probe));
          if (eq < bestEq) {
            bestEq = eq;
            best = i;
          }
        }
        final after = gen.boards[best];
        final won = after[kOff] == kCheckers;
        flipInto(after, next);
        if (won) {
          wonOutputs(winValue(variant, after), target);
        } else {
          flipOutputs(net.evaluate(variant, next), target);
        }
        net.evaluate(variant, board);
        net.learn(target, rate);
        if (won) break;
        board.setAll(0, next);
      }
    }
    port.send((50, plies));
    now = DateTime.now().millisecondsSinceEpoch;
  }
  port.send(null);
}
