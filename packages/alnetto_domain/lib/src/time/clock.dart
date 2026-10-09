/// Abstract interface for querying the current point in time.
///
/// Abstracting time retrieval ensures that domain logic, recurrence calculations,
/// and test suites remain completely deterministic and decoupled from system time.
abstract interface class Clock {
  /// Returns the current [DateTime].
  DateTime now();
}

/// Default production [Clock] implementation delegating directly to [DateTime.now].
final class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}

/// Immutable [Clock] implementation that always returns a constant, predefined [DateTime].
final class FixedClock implements Clock {
  const new(this.fixedTime);

  /// The immutable point in time returned by this clock.
  final DateTime fixedTime;

  @override
  DateTime now() => fixedTime;
}

/// Controllable test double [Clock] allowing tests to explicitly simulate time progression.
final class FakeClock implements Clock {
  new(this.current);

  /// The current point in time tracked by this fake clock.
  DateTime current;

  @override
  DateTime now() => current;

  /// Advances the clock forward by [duration].
  void advance(Duration duration) {
    current = current.add(duration);
  }

  /// Rewinds the clock backward by [duration].
  void rewind(Duration duration) {
    current = current.subtract(duration);
  }
}
