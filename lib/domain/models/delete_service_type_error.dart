/// Why a service type cannot be deleted.
///
/// A deliberate deviation from the Kotlin app, which deletes service types
/// unconditionally and leaves orphaned records (roadmap D4). The database
/// has no foreign keys, so these guards are the only thing keeping services
/// and reminders from pointing at a missing type. They are checked in
/// declaration order and the first that applies is reported:
///
/// ```dart
/// final message = switch (error) {
///   ServiceTypeHasServicesError() => 'Delete its services first',
///   ServiceTypeHasServiceRemindersError() => 'Delete its reminders first',
/// };
/// ```
sealed class DeleteServiceTypeError implements Exception {
  const DeleteServiceTypeError();
}

/// Services still use the service type.
final class ServiceTypeHasServicesError extends DeleteServiceTypeError {
  /// Creates the error.
  const ServiceTypeHasServicesError();

  @override
  String toString() => 'DeleteServiceTypeError: the service type has services';
}

/// No service uses the service type, but service reminders still do.
final class ServiceTypeHasServiceRemindersError extends DeleteServiceTypeError {
  /// Creates the error.
  const ServiceTypeHasServiceRemindersError();

  @override
  String toString() =>
      'DeleteServiceTypeError: the service type has service reminders';
}
