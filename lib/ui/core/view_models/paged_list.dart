import 'dart:async';

/// Watches a query to fetch the first `limit` rows, live.
typedef WatchPage<T> = Stream<List<T>> Function(int limit);

/// A live list that grows a page at a time, for a ViewModel to own.
///
/// It listens to `watch(limit)`, starting with [pageSize] rows; [loadMore]
/// re-subscribes with a bigger limit. [watch] swaps the query (e.g. when a
/// vehicle filter changes): the previous subscription is cancelled and the
/// list restarts from the first page. `onChanged` runs after every change,
/// so the owner can call `notifyListeners`.
class PagedList<T> {
  /// Creates a list over `watch`; it subscribes immediately.
  PagedList({
    required WatchPage<T> watch,
    required this._onChanged,
    this.pageSize = 20,
  }) {
    this.watch(watch);
  }

  /// The number of rows added by each page.
  final int pageSize;

  final void Function() _onChanged;
  late WatchPage<T> _watch;
  StreamSubscription<List<T>>? _subscription;
  int _limit = 0;
  bool _disposed = false;

  List<T> _items = const [];

  /// The rows loaded so far, newest data from the stream.
  List<T> get items => _items;

  bool _loading = true;

  /// Whether the first page of the current query hasn't arrived yet.
  bool get loading => _loading;

  bool _loadingMore = false;

  /// Whether a [loadMore] page hasn't arrived yet; further [loadMore] calls
  /// are ignored until it does. A failure ends it too, and clears [hasMore]
  /// until the next emission or [watch].
  bool get loadingMore => _loadingMore;

  bool _hasMore = false;

  /// Whether the last emission filled the limit, so more rows may exist.
  bool get hasMore => _hasMore;

  Object? _error;

  /// The last stream error, cleared by the next emission.
  Object? get error => _error;

  /// Replaces the query and restarts from the first page.
  void watch(WatchPage<T> watch) {
    _watch = watch;
    _items = const [];
    _loading = true;
    _loadingMore = false;
    _hasMore = false;
    _error = null;
    _subscribe(pageSize);
  }

  /// Extends the limit by one page; ignored while the first page or a
  /// previous [loadMore] page is loading, or when no more rows exist, so
  /// views may call it on every scroll or footer build.
  void loadMore() {
    if (_disposed || _loading || _loadingMore || !_hasMore) return;
    _loadingMore = true;
    _subscribe(_limit + pageSize);
  }

  /// Cancels the subscription; the list stops changing.
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  void _subscribe(int limit) {
    if (_disposed) return;
    unawaited(_subscription?.cancel());
    _limit = limit;
    _subscription = _watch(limit).listen(
      (rows) {
        _items = List.unmodifiable(rows);
        _loading = false;
        _loadingMore = false;
        _hasMore = rows.length >= limit;
        _error = null;
        _onChanged();
      },
      onError: (Object error) {
        _loading = false;
        _loadingMore = false;
        // Stop paging: views call loadMore from the paging footer, so a
        // query that keeps failing would otherwise be retried forever.
        _hasMore = false;
        _error = error;
        _onChanged();
      },
    );
    _onChanged();
  }
}
