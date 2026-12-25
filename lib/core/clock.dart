/// One clock for the whole app.
///
/// Screens and the report read the time through here, so a test can freeze it
/// and a store frame is the same image every run. Nothing else may call
/// DateTime.now() directly except a stopwatch that measures elapsed time in the
/// same run - that is not a wall-clock fact and cannot move a frame.
///
/// The shape is the kit's (health/kit lib/core/clock.dart): a function field
/// with a real default, so the app is unchanged in production and a test can pin
/// it without a define.
class AppClock {
  AppClock._();

  static DateTime Function() _now = DateTime.now;

  static DateTime now() => _now();

  static void freeze(DateTime value) => _now = () => value;

  static void reset() => _now = DateTime.now;
}
