import '../../utils/result.dart';

/// Runs [body] and wraps its outcome in a [Result].
///
/// Any [Exception] (e.g. a `SqliteException` from drift) becomes
/// [Result.error]; an [Error] is a bug and propagates.
Future<Result<T>> guarded<T>(Future<T> Function() body) async {
  try {
    return Result.ok(await body());
  } on Exception catch (e) {
    return Result.error(e);
  }
}
