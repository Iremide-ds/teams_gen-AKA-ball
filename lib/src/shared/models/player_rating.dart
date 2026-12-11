/// The 1–5 skill rating given to each player.
abstract final class PlayerRating {
  static const min = 1;
  static const max = 5;
  static const initial = 3;

  static const _averageDecimals = 1;

  /// A single rating, e.g. `4/5`.
  static String label(int rating) => '$rating/$max';

  /// An average rating to one decimal place, e.g. `3.5`.
  static String average(double rating) =>
      rating.toStringAsFixed(_averageDecimals);
}
