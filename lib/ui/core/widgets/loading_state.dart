import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// A progress indicator for a list that is loading
/// (`docs/07-design-system.md` §6.7).
///
/// Local DB streams are near-instant, so it shows nothing for [delay] and
/// only then a [CircularProgressIndicator]; this avoids a spinner flash on
/// every screen change. [LoadingState.new] centres it in the available
/// space; [LoadingState.footer] is the 32dp row under a paged list that is
/// loading its next page (shown at once, it follows a scroll).
class LoadingState extends StatefulWidget {
  /// Creates a centred loading indicator that appears after [delay].
  const LoadingState({this.delay = defaultDelay, super.key}) : _footer = false;

  /// Creates the paging footer: a 32dp indicator row, no delay.
  const LoadingState.footer({super.key})
    : delay = Duration.zero,
      _footer = true;

  /// How long a full-screen load stays blank before the spinner appears.
  static const Duration defaultDelay = Duration(milliseconds: 300);

  /// The indicator size in the paging footer.
  static const double footerIndicatorSize = 32;

  /// How long to wait before showing the indicator.
  final Duration delay;

  final bool _footer;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState> {
  Timer? _timer;
  late bool _visible = widget.delay == Duration.zero;

  @override
  void initState() {
    super.initState();
    if (!_visible) {
      _timer = Timer(widget.delay, () => setState(() => _visible = true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget._footer) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Center(
          child: SizedBox.square(
            dimension: LoadingState.footerIndicatorSize,
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    return Center(
      child: _visible
          ? const CircularProgressIndicator()
          : const SizedBox.shrink(),
    );
  }
}
