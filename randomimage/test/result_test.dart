import 'package:flutter_test/flutter_test.dart';
import 'package:randomimage/core/errors/failure.dart';
import 'package:randomimage/core/result/result.dart';

void main() {
  group('Result<T>', () {
    test('fold ok', () {
      final r = Result.ok(42);
      final out = r.fold(err: (_) => -1, ok: (v) => v + 1);
      expect(out, 43);
    });

    test('fold err', () {
      final r = Result<int>.err(const UnknownFailure(message: 'x'));
      final out = r.fold(err: (_) => 5, ok: (v) => v + 1);
      expect(out, 5);
    });

    test('map preserves ok', () {
      final r = Result.ok(3);
      final m = r.map((v) => v * 2);
      expect(m.isOk, true);
      expect(m.value, 6);
    });

    test('map preserves err', () {
      final r = Result<int>.err(const UnknownFailure());
      final m = r.map((v) => v * 2);
      expect(m.isErr, true);
      expect(m.failure, isA<Failure>());
    });

    test('flatMap combines ok', () {
      final r = Result.ok(2);
      final m = r.flatMap<String>((v) => Result.ok('v=$v'));
      expect(m.isOk, true);
      expect(m.value, 'v=2');
    });

    test('getOrElse returns fallback on err', () {
      final r = Result<int>.err(const UnknownFailure());
      final v = r.getOrElse((_) => 99);
      expect(v, 99);
    });
  });
}
