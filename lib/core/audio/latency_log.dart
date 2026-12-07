/// Keeps the last [capacity] latencies (capture → note on the bus) so a
/// debug badge can show them. Goal: under 100 ms (CLAUDE.md).
class LatencyLog {
  LatencyLog({this.capacity = 50});

  final int capacity;
  final List<int> _latenciesMs = [];

  void record(int latencyMs) {
    _latenciesMs.add(latencyMs);
    if (_latenciesMs.length > capacity) _latenciesMs.removeAt(0);
  }

  int get count => _latenciesMs.length;

  int? get lastMs => _latenciesMs.isEmpty ? null : _latenciesMs.last;

  double? get averageMs => _latenciesMs.isEmpty
      ? null
      : _latenciesMs.reduce((a, b) => a + b) / _latenciesMs.length;

  /// 95 % of latencies are at or below this.
  int? get p95Ms {
    if (_latenciesMs.isEmpty) return null;
    final sorted = [..._latenciesMs]..sort();
    return sorted[((sorted.length - 1) * 0.95).round()];
  }
}
