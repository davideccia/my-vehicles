/// The four-segment tank level gauge shown for a refuel's tank status.
library;

/// The number of segments in the gauge; each covers 25 percentage points.
const int tankGaugeSegmentCount = 4;

const int _segmentSpan = 100 ~/ tankGaugeSegmentCount;

/// How full segment [index] (0-based, from empty to full) is for a tank
/// [status] in percent, from 0.0 to 1.0.
///
/// Segment `i` covers `[25 * i, 25 * (i + 1)]`: it is full when [status]
/// reaches its end, empty when [status] is at or below its start, and
/// partly filled in between. For 60 the segments read `[1, 1, 0.4, 0]`.
double segmentFill(int status, int index) {
  final start = index * _segmentSpan;
  final end = start + _segmentSpan;
  if (status >= end) return 1;
  if (status <= start) return 0;
  return (status - start) / _segmentSpan;
}
