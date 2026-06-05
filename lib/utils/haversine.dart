import 'dart:math' show cos, sqrt, asin, sin, pi;

class HaversineUtils {
  static const double earthRadius = 6371; // km

  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295; // Math.PI / 180
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + 
          c(lat1 * p) * c(lat2 * p) * 
          (1 - c((lon2 - lon1) * p)) / 2;

    return earthRadius * 2 * asin(sqrt(a));
  }

  static String formatDistance(double distance) {
    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} m';
    }
    return '${distance.toStringAsFixed(2)} km';
  }

  static Map<String, String> estimateTimes(double distance) {
    // Walking speed: ~5 km/h
    // Bicycle speed: ~15 km/h
    // Car speed: ~40 km/h (average city traffic)

    return {
      'walking': _formatTime(distance / 5),
      'bicycle': _formatTime(distance / 15),
      'car': _formatTime(distance / 40),
    };
  }

  static String _formatTime(double hours) {
    if (hours < 1) {
      final minutes = (hours * 60).round();
      return '$minutes min';
    }
    final h = hours.floor();
    final m = ((hours - h) * 60).round();
    if (m == 0) return '$h h';
    return '$h h $m min';
  }
}
