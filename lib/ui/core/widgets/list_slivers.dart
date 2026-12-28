import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';
import 'loading_state.dart';

/// Fills the rest of a scroll view with [child] centred: the loading, error
/// or empty state of a list screen.
class StateSliver extends StatelessWidget {
  /// Creates a sliver filling the remaining space with [child].
  const StateSliver({required this.child, super.key});

  /// The state shown, e.g. `LoadingState`, `ErrorState` or `EmptyState`.
  final Widget child;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(child: child),
    ),
  );
}

/// A padded list of [itemCount] items [spacing] apart, ending with the
/// paging footer while [hasMore] (never, for a list loaded in full).
///
/// The footer calls [onLoadMore] after every frame it is built in (it is
/// built as it scrolls near the viewport): the owner's paged list ignores
/// repeat calls while a page is loading (`PagedList.loadMore`).
class PagedSliverList extends StatelessWidget {
  /// Creates a paged list sliver.
  const PagedSliverList({
    required this.itemCount,
    required this.itemBuilder,
    required this.padding,
    this.hasMore = false,
    this.onLoadMore,
    this.spacing = AppSpacing.md,
    super.key,
  });

  /// The number of items loaded.
  final int itemCount;

  /// Builds the item at an index below [itemCount].
  final NullableIndexedWidgetBuilder itemBuilder;

  /// Whether more items may exist: shows the footer.
  final bool hasMore;

  /// Asks for the next page; needed when [hasMore].
  final VoidCallback? onLoadMore;

  /// The space around the list.
  final EdgeInsetsGeometry padding;

  /// The gap between items.
  final double spacing;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: padding,
    sliver: SliverList.separated(
      itemCount: itemCount + (hasMore && onLoadMore != null ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: spacing),
      itemBuilder: (context, index) => index == itemCount
          ? _LoadMoreFooter(onLoadMore: onLoadMore!)
          : itemBuilder(context, index),
    ),
  );
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.onLoadMore});

  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    // Not during build: loading notifies the listeners synchronously.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) onLoadMore();
    });
    return const LoadingState.footer();
  }
}
