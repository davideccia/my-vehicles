import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/ui/core/view_models/paged_list.dart';

/// A fake query over [rows]: each subscription gets the first `limit` rows,
/// and [requested] records every limit asked for.
class _FakeQuery {
  _FakeQuery(this.rows);

  final List<int> rows;
  final requested = <int>[];
  final controllers = <StreamController<List<int>>>[];

  Stream<List<int>> call(int limit) {
    requested.add(limit);
    final controller = StreamController<List<int>>();
    controllers.add(controller);
    controller.add(rows.take(limit).toList());
    return controller.stream;
  }
}

void main() {
  group('PagedList', () {
    test('starts loading, then holds the first page', () async {
      final query = _FakeQuery(List.generate(5, (i) => i));
      var changes = 0;
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () => changes++,
        pageSize: 3,
      );
      expect(list.loading, isTrue);

      await pumpEventQueue();

      expect(list.loading, isFalse);
      expect(list.items, [0, 1, 2]);
      expect(list.hasMore, isTrue);
      expect(changes, greaterThanOrEqualTo(2));
      list.dispose();
    });

    test('loadMore grows the limit by one page', () async {
      final query = _FakeQuery(List.generate(5, (i) => i));
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      list.loadMore();
      await pumpEventQueue();

      expect(query.requested, [3, 6]);
      expect(list.items, [0, 1, 2, 3, 4]);
      expect(list.hasMore, isFalse);
    });

    test('loadMore is ignored while the next page is arriving', () async {
      final query = _FakeQuery(List.generate(10, (i) => i));
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      list.loadMore();
      expect(list.loadingMore, isTrue);
      expect(list.hasMore, isTrue);
      list.loadMore();
      list.loadMore();
      expect(query.requested, [3, 6]);

      await pumpEventQueue();
      expect(list.loadingMore, isFalse);
      expect(list.items, hasLength(6));

      list.loadMore();
      expect(query.requested, [3, 6, 9]);
      list.dispose();
    });

    test('a failed page ends loadingMore and stops paging', () async {
      final rows = List.generate(10, (i) => i);
      var fail = false;
      final requested = <int>[];
      final list = PagedList<int>(
        watch: (limit) {
          requested.add(limit);
          return fail
              ? Stream.error(Exception('db'))
              : Stream.value(rows.take(limit).toList());
        },
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      fail = true;
      list.loadMore();
      expect(list.loadingMore, isTrue);
      await pumpEventQueue();
      expect(list.loadingMore, isFalse);
      expect(list.error, isA<Exception>());
      expect(list.hasMore, isFalse);
      expect(list.items, [0, 1, 2]);

      fail = false;
      list.loadMore();
      expect(requested, [3, 6]);
      list.dispose();
    });

    test('watch resets loadingMore', () async {
      final query = _FakeQuery(List.generate(10, (i) => i));
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();
      list.loadMore();

      list.watch(query.call);

      expect(list.loadingMore, isFalse);
      list.dispose();
    });

    test('loadMore is ignored when no more rows exist', () async {
      final query = _FakeQuery([1]);
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      list.loadMore();

      expect(query.requested, [3]);
    });

    test('watch swaps the query, cancels the old one, restarts', () async {
      final first = _FakeQuery(List.generate(10, (i) => i));
      final second = _FakeQuery([100, 101]);
      final list = PagedList<int>(
        watch: first.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();
      list.loadMore();
      await pumpEventQueue();

      list.watch(second.call);
      expect(list.loading, isTrue);
      expect(list.items, isEmpty);
      await pumpEventQueue();

      expect(second.requested, [3]);
      expect(list.items, [100, 101]);
      expect(first.controllers.every((c) => !c.hasListener), isTrue);
    });

    test('a stream error is exposed and cleared by the next rows', () async {
      final query = _FakeQuery([1, 2]);
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      query.controllers.last.addError(Exception('db'));
      await pumpEventQueue();
      expect(list.error, isA<Exception>());

      query.controllers.last.add([3]);
      await pumpEventQueue();
      expect(list.error, isNull);
      expect(list.items, [3]);
    });

    test('dispose cancels the subscription', () async {
      final query = _FakeQuery([1]);
      final list = PagedList<int>(
        watch: query.call,
        onChanged: () {},
        pageSize: 3,
      );
      await pumpEventQueue();

      list.dispose();
      await pumpEventQueue();

      expect(query.controllers.single.hasListener, isFalse);
    });
  });
}
