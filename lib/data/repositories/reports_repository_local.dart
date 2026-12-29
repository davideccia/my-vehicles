import 'dart:async';

import '../../domain/models/report_data.dart';
import '../services/database/app_database.dart';
import 'reports_repository.dart';
import 'row_mappers.dart';

/// [ReportsRepository] on the local drift database.
class ReportsRepositoryLocal implements ReportsRepository {
  /// Creates the repository on [database].
  ReportsRepositoryLocal({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  @override
  Stream<ReportData> watchReportData() => _combineLatest5(
    _db.vehicleDao.watchAll().map((rows) => rows.map(vehicleFromRow).toList()),
    _db.vehicleRefuelDao.watchAllChronological().map(
      (rows) => rows.map(refuelFromRow).toList(),
    ),
    _db.vehicleServiceDao.watchAllChronological().map(
      (rows) => rows.map(serviceFromRow).toList(),
    ),
    _db.vehicleServiceTypeDao.watchAll().map(
      (rows) => rows.map(serviceTypeFromRow).toList(),
    ),
    _db.vehicleServiceReminderDao.watchAll().map(
      (rows) => rows.map(reminderFromRow).toList(),
    ),
    (vehicles, refuels, services, serviceTypes, reminders) => ReportData(
      vehicles: vehicles,
      refuels: refuels,
      services: services,
      serviceTypes: serviceTypes,
      reminders: reminders,
    ),
  );
}

/// [_combineLatest] of five streams of different types, each snapshot
/// passed to [combine] with its static types.
Stream<R> _combineLatest5<A, B, C, D, E, R>(
  Stream<A> a,
  Stream<B> b,
  Stream<C> c,
  Stream<D> d,
  Stream<E> e,
  R Function(A a, B b, C c, D d, E e) combine,
) => _combineLatest<Object?>([a, b, c, d, e])
    .map((v) => combine(v[0] as A, v[1] as B, v[2] as C, v[3] as D, v[4] as E));

/// Emits the latest value of every stream in [sources] once each has
/// emitted, then again on every new value; forwards errors and closes once
/// every source is done. Cancelling the result cancels every source.
Stream<List<T>> _combineLatest<T>(List<Stream<T>> sources) {
  final controller = StreamController<List<T>>();
  final subscriptions = <StreamSubscription<T>>[];
  controller
    ..onListen = () {
      final latest = List<T?>.filled(sources.length, null);
      final seen = List<bool>.filled(sources.length, false);
      var done = 0;
      for (var i = 0; i < sources.length; i++) {
        subscriptions.add(
          sources[i].listen(
            (value) {
              latest[i] = value;
              seen[i] = true;
              if (seen.every((s) => s)) {
                controller.add(List<T>.unmodifiable(latest.cast<T>()));
              }
            },
            onError: controller.addError,
            onDone: () {
              if (++done == sources.length) unawaited(controller.close());
            },
          ),
        );
      }
    }
    ..onPause = () {
      for (final s in subscriptions) {
        s.pause();
      }
    }
    ..onResume = () {
      for (final s in subscriptions) {
        s.resume();
      }
    }
    ..onCancel = () async {
      final cancelling = [for (final s in subscriptions) s.cancel()];
      subscriptions.clear();
      await Future.wait(cancelling);
    };
  return controller.stream;
}
