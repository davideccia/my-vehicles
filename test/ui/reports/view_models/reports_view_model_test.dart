import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/data/repositories/reports_repository.dart';
import 'package:my_vehicles/domain/models/report_data.dart';
import 'package:my_vehicles/domain/models/report_filter.dart';
import 'package:my_vehicles/domain/models/report_period.dart';
import 'package:my_vehicles/domain/models/vehicle.dart';
import 'package:my_vehicles/ui/reports/view_models/reports_view_model.dart';

import '../../../domain/reports/report_fixtures.dart';

/// Hands out a fresh stream per subscription, so a retry can listen again.
class _FakeReportsRepository implements ReportsRepository {
  final controllers = <StreamController<ReportData>>[];
  int cancelled = 0;

  StreamController<ReportData> get current => controllers.last;

  @override
  Stream<ReportData> watchReportData() {
    final controller = StreamController<ReportData>(
      onCancel: () => cancelled++,
    );
    controllers.add(controller);
    return controller.stream;
  }
}

final _today = day(2026, 12, 28);

final _a = vehicle('A');
final _b = vehicle('B');

ReportData _data({List<Vehicle>? vehicles}) => ReportData(
  vehicles: vehicles ?? [_a, _b],
  refuels: [
    refuel('ra', 'A', (2026, 3, 10), totalPrice: 50),
    refuel('rb', 'B', (2026, 4, 10), totalPrice: 30),
    refuel('old', 'A', (2024, 5, 1), totalPrice: 1000),
  ],
  services: const [],
  serviceTypes: const [],
  reminders: const [],
);

void main() {
  late _FakeReportsRepository repository;

  ReportsViewModel build() {
    final viewModel = ReportsViewModel(
      reportsRepository: repository,
      today: () => _today,
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  double totalSpend(ReportsViewModel viewModel) => switch (viewModel.state) {
    ReportsReady(:final report) => report.spend.total,
    final other => fail('expected Ready, got $other'),
  };

  setUp(() => repository = _FakeReportsRepository());

  test('starts Loading with All vehicles and the last 12 months', () {
    final viewModel = build();
    expect(viewModel.state, isA<ReportsLoading>());
    expect(viewModel.filter, const ReportFilter());
    expect(viewModel.filter.vehicleId, isNull);
    expect(viewModel.filter.period, ReportPeriod.last12Months);
    expect(viewModel.vehicles, isEmpty);
    expect(viewModel.displayedBounds, period((2026, 1, 1), (2026, 12, 28)));
  });

  test('a snapshot makes the report Ready with the vehicles', () async {
    final viewModel = build();
    var notified = 0;
    viewModel.addListener(() => notified++);

    repository.current.add(_data());
    await pumpEventQueue();

    expect(viewModel.vehicles.map((v) => v.id), ['A', 'B']);
    expect(totalSpend(viewModel), closeTo(80, 1e-9));
    expect(notified, 1);
  });

  test('exposes today and the earliest record day of any vehicle', () async {
    final viewModel = build();
    expect(viewModel.today, _today);
    expect(viewModel.firstRecordDay, isNull);

    repository.current.add(_data());
    await pumpEventQueue();
    expect(viewModel.firstRecordDay, day(2024, 5, 1));

    // The selected vehicle does not narrow it: the picker range stays.
    await viewModel.setVehicle.execute('B');
    expect(viewModel.firstRecordDay, day(2024, 5, 1));
  });

  test('no vehicles: NoVehicles instead of a report', () async {
    final viewModel = build();
    repository.current.add(ReportData.empty);
    await pumpEventQueue();
    expect(viewModel.state, isA<ReportsNoVehicles>());
  });

  test('a new snapshot recomputes the report', () async {
    final viewModel = build();
    repository.current.add(_data());
    await pumpEventQueue();

    final more = _data();
    repository.current.add(
      ReportData(
        vehicles: more.vehicles,
        refuels: [
          ...more.refuels,
          refuel('new', 'B', (2026, 12, 1), totalPrice: 20),
        ],
        services: const [],
        serviceTypes: const [],
        reminders: const [],
      ),
    );
    await pumpEventQueue();
    expect(totalSpend(viewModel), closeTo(100, 1e-9));
  });

  test('setVehicle recomputes synchronously from the last snapshot', () async {
    final viewModel = build();
    repository.current.add(_data());
    await pumpEventQueue();

    unawaited(viewModel.setVehicle.execute('A'));
    expect(viewModel.filter.vehicleId, 'A');
    expect(totalSpend(viewModel), closeTo(50, 1e-9));

    // A command joins a run still in flight; let the first one finish.
    await pumpEventQueue();
    unawaited(viewModel.setVehicle.execute(null));
    expect(viewModel.filter.vehicleId, isNull);
    expect(totalSpend(viewModel), closeTo(80, 1e-9));
    expect(repository.controllers, hasLength(1), reason: 'no requery');
  });

  test('setPeriod recomputes and updates the displayed range', () async {
    final viewModel = build();
    repository.current.add(_data());
    await pumpEventQueue();

    unawaited(viewModel.setPeriod.execute(ReportPeriod.allTime));
    expect(viewModel.filter.period, ReportPeriod.allTime);
    expect(totalSpend(viewModel), closeTo(1080, 1e-9));
    expect(
      viewModel.displayedBounds,
      PeriodBounds(from: day(2024, 5, 1), to: _today),
    );

    // A command joins a run still in flight; let the first one finish.
    await pumpEventQueue();
    unawaited(viewModel.setPeriod.execute(ReportPeriod.lastYear));
    expect(totalSpend(viewModel), 0);
    expect(viewModel.displayedBounds, period((2025, 1, 1), (2025, 12, 31)));
    expect(repository.controllers, hasLength(1), reason: 'no requery');
  });

  test('a filter change before the first snapshot stays Loading', () {
    final viewModel = build();
    unawaited(viewModel.setPeriod.execute(ReportPeriod.thisMonth));
    expect(viewModel.state, isA<ReportsLoading>());
    expect(viewModel.displayedBounds, period((2026, 12, 1), (2026, 12, 28)));
  });

  test('all time shows no range until there is data', () {
    final viewModel = build();
    unawaited(viewModel.setPeriod.execute(ReportPeriod.allTime));
    expect(viewModel.displayedBounds, isNull);
  });

  test('resets to All vehicles when the selected one is deleted', () async {
    final viewModel = build();
    repository.current.add(_data());
    await pumpEventQueue();
    unawaited(viewModel.setVehicle.execute('B'));
    expect(totalSpend(viewModel), closeTo(30, 1e-9));

    repository.current.add(_data(vehicles: [_a]));
    await pumpEventQueue();
    expect(viewModel.filter.vehicleId, isNull);
    expect(viewModel.filter.period, ReportPeriod.last12Months);
    expect(viewModel.vehicles.map((v) => v.id), ['A']);
    expect(totalSpend(viewModel), closeTo(50, 1e-9), reason: 'orphan B row');
  });

  test('a stream error shows Error; retry resubscribes', () async {
    final viewModel = build();
    repository.current.addError(StateError('boom'));
    await pumpEventQueue();
    expect(
      viewModel.state,
      isA<ReportsError>().having((s) => s.error, 'error', isA<StateError>()),
    );

    await viewModel.retry.execute();
    expect(repository.cancelled, 1);
    expect(repository.controllers, hasLength(2));
    expect(viewModel.state, isA<ReportsLoading>());

    repository.current.add(_data());
    await pumpEventQueue();
    expect(totalSpend(viewModel), closeTo(80, 1e-9));
  });

  test('a filter change keeps the Error, not a stale report', () async {
    final viewModel = build();
    repository.current.add(_data());
    await pumpEventQueue();
    repository.current.addError(StateError('boom'));
    await pumpEventQueue();

    await viewModel.setPeriod.execute(ReportPeriod.allTime);
    expect(viewModel.state, isA<ReportsError>());
    expect(viewModel.filter.period, ReportPeriod.allTime);
  });

  test('dispose cancels the subscription', () async {
    final viewModel = ReportsViewModel(
      reportsRepository: repository,
      today: () => _today,
    );
    await pumpEventQueue();
    viewModel.dispose();
    await pumpEventQueue();
    expect(repository.cancelled, 1);
  });
}
