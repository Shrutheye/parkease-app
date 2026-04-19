import 'dart:developer';
import 'dart:math' as math;

/// Location and distance calculation helpers.
class LocationHelper {
  LocationHelper._();

  /// Earth's radius in kilometers.
  static const double _earthRadiusKm = 6371.0;

  /// Calculates the distance between two points using the Haversine formula.
  /// Returns distance in kilometers.
  static double distanceBetween(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  /// Formats distance for display.
  /// Under 1 km shows meters, otherwise km with 1 decimal.
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      final meters = (distanceKm * 1000).round();
      return '${meters}m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  /// Estimates walking time in minutes at 5 km/h.
  static int estimateWalkingTime(double distanceKm) {
    return (distanceKm / 5 * 60).ceil();
  }

  /// Estimates driving time in minutes at 30 km/h (city average).
  static int estimateDrivingTime(double distanceKm) {
    return (distanceKm / 30 * 60).ceil();
  }

  /// Converts degrees to radians.
  static double _toRadians(double degrees) {
    return degrees * math.pi / 180;
  }

  /// Validates latitude range (-90 to 90).
  static bool isValidLatitude(double lat) => lat >= -90 && lat <= 90;

  /// Validates longitude range (-180 to 180).
  static bool isValidLongitude(double lon) => lon >= -180 && lon <= 180;

  /// Formats coordinates for display.
  static String formatCoordinates(double lat, double lon) {
    return '${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}';
  }

  /// Logs location info for debugging.
  static void logLocation(String label, double lat, double lon) {
    log('$label: ${formatCoordinates(lat, lon)}', name: 'Location');
  }
}
