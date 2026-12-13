import 'package:askwise_ai/core/error/exceptions.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Ok exposes value and no failure', () {
      const r = Ok(42);
      expect(r.isOk, isTrue);
      expect(r.isErr, isFalse);
      expect(r.valueOrNull, 42);
      expect(r.failureOrNull, isNull);
    });

    test('Err exposes failure and no value', () {
      const r = Err<int>(NetworkFailure());
      expect(r.isErr, isTrue);
      expect(r.valueOrNull, isNull);
      expect(r.failureOrNull, isA<NetworkFailure>());
    });

    test('map transforms Ok and passes Err through', () {
      expect(const Ok(2).map((v) => v * 2), const Ok(4));
      expect(
        const Err<int>(NetworkFailure()).map((v) => v * 2),
        const Err<int>(NetworkFailure()),
      );
    });

    test('flatMap chains async results and short-circuits on Err', () async {
      expect(await const Ok(2).flatMap((v) async => Ok('$v!')), const Ok('2!'));
      var called = false;
      final r = await const Err<int>(StorageFailure()).flatMap((v) async {
        called = true;
        return Ok(v);
      });
      expect(called, isFalse);
      expect(r.failureOrNull, isA<StorageFailure>());
    });

    test('fold selects the matching branch', () {
      expect(const Ok(1).fold((v) => 'ok $v', (f) => 'err'), 'ok 1');
      expect(
        const Err<int>(UnknownFailure()).fold((v) => 'ok', (f) => f.code.name),
        'unknown',
      );
    });

    test('guard wraps return values and maps thrown errors', () async {
      expect(await Result.guard(() async => 'x'), const Ok('x'));
      final err = await Result.guard<int>(
        () async => throw const StorageException('disk full'),
      );
      expect(err.failureOrNull, isA<StorageFailure>());
    });

    test('guard uses a custom onError mapping', () async {
      final err = await Result.guard<int>(
        () async => throw StateError('boom'),
        onError: (e, _) => const StorageFailure('custom'),
      );
      expect(err.failureOrNull, const StorageFailure('custom'));
    });

    test('equality and hashCode are value based', () {
      expect(const Ok(1).hashCode, const Ok(1).hashCode);
      expect(
        const Err<int>(NetworkFailure()),
        const Err<int>(NetworkFailure()),
      );
      expect(const Ok(1).toString(), 'Ok(1)');
      expect(unit.toString(), 'unit');
      expect(
        const Err<int>(NetworkFailure()).toString(),
        contains('NetworkFailure'),
      );
    });

    test('asResult converts stream errors into Err values', () async {
      final events = await Stream<int>.multi((c) {
        c
          ..add(1)
          ..addError(const StorageException('x'))
          ..add(2)
          ..close();
      }).asResult().toList();
      expect(events[0], const Ok(1));
      expect(events[1].failureOrNull, isA<StorageFailure>());
      expect(events[2], const Ok(2));
    });
  });

  group('Failure', () {
    test('fromCode round-trips every code', () {
      for (final code in FailureCode.values) {
        expect(Failure.fromCode(code).code, code);
      }
    });

    test('FailureCode.fromName falls back to unknown', () {
      expect(FailureCode.fromName('rateLimited'), FailureCode.rateLimited);
      expect(FailureCode.fromName('nope'), FailureCode.unknown);
      expect(FailureCode.fromName(null), FailureCode.unknown);
    });

    test('retryability', () {
      expect(const NetworkFailure().isRetryable, isTrue);
      expect(const RateLimitFailure().isRetryable, isTrue);
      expect(const ServerFailure().isRetryable, isTrue);
      expect(const UnauthorizedFailure().isRetryable, isFalse);
      expect(const ValidationFailure('x').isRetryable, isFalse);
      expect(const CancelledFailure().isRetryable, isFalse);
    });

    test('toString includes type and message', () {
      expect(
        const ValidationFailure('bad').toString(),
        'ValidationFailure(bad)',
      );
    });
  });
}
