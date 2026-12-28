import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/vehicle_service_type_repository.dart';
import '../../../domain/models/delete_service_type_error.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../utils/command.dart';

/// State and actions of the service types screen.
///
/// Holds every service type, live, and one command per user action. The
/// view listens to a command to react to its [Command.result], e.g. a
/// [DeleteServiceTypeError] when the type is still in use.
class ServiceTypesViewModel extends ChangeNotifier {
  /// Creates the ViewModel and subscribes to the service types.
  ServiceTypesViewModel({
    required VehicleServiceTypeRepository serviceTypeRepository,
  }) : _repository = serviceTypeRepository {
    add = Command1(_repository.add);
    edit = Command1(_repository.update);
    delete = Command1(_repository.delete);
    _subscription = _repository.watchAll().listen(
      (types) {
        _serviceTypes = List.unmodifiable(types);
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _loading = false;
        _error = error;
        notifyListeners();
      },
    );
  }

  final VehicleServiceTypeRepository _repository;
  late final StreamSubscription<List<VehicleServiceType>> _subscription;

  List<VehicleServiceType> _serviceTypes = const [];

  /// Every service type ordered by label, live; empty until the first
  /// emission.
  List<VehicleServiceType> get serviceTypes => _serviceTypes;

  bool _loading = true;

  /// Whether the first emission (or error) of the service types hasn't
  /// arrived yet.
  bool get loading => _loading;

  Object? _error;

  /// The last error of the service types stream, cleared by the next
  /// emission.
  Object? get error => _error;

  /// Stores a new service type (its `id` is ignored) and returns the stored
  /// copy.
  late final Command1<VehicleServiceType, VehicleServiceType> add;

  /// Overwrites a service type, matched by id.
  late final Command1<void, VehicleServiceType> edit;

  /// Deletes the service type with the given id; fails with a
  /// [DeleteServiceTypeError] while services or reminders use it.
  late final Command1<void, String> delete;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    add.dispose();
    edit.dispose();
    delete.dispose();
    super.dispose();
  }
}
