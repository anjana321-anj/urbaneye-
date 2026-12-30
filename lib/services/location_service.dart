import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Result of reading the phone location (US-06) or moving the pin (US-07).
class LocationResult {
  final double latitude;
  final double longitude;
  final String address;
  final int? ward;

  LocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.ward,
  });
}

class LocationService {
  /// US-06: asks permission on first use and reads the current position.
  /// Throws a readable message if GPS is off so the UI can ask the user
  /// to turn it on or set the location manually.
  static Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("GPS is turned off. Turn it on or set the location on the map.");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception("Location permission denied. Set the location on the map.");
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return reverseGeocode(position.latitude, position.longitude);
  }

  static Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// US-06 / US-07: nearest address and ward for a coordinate.
  static Future<LocationResult> reverseGeocode(double lat, double lng) async {
    String address = "${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}";
    int? ward;
    try {
      final places = await placemarkFromCoordinates(lat, lng);
      if (places.isNotEmpty) {
        final p = places.first;
        final parts = <String>[
          if ((p.street ?? '').isNotEmpty) p.street!,
          if ((p.subLocality ?? '').isNotEmpty) p.subLocality!,
          if ((p.locality ?? '').isNotEmpty) p.locality!,
        ];
        if (parts.isNotEmpty) address = parts.toSet().join(", ");
        ward = parseWard([
          p.name,
          p.street,
          p.subLocality,
          p.subAdministrativeArea,
        ].whereType<String>().join(" "));
      }
    } catch (_) {
      // geocoder not available offline: keep the coordinates as address
    }
    return LocationResult(
      latitude: lat,
      longitude: lng,
      address: address,
      ward: ward,
    );
  }

  /// Nepali addresses often contain "Ward 10" / "Wada No. 10" / "-10".
  static int? parseWard(String text) {
    final match = RegExp(r'(?:ward|wada)\s*(?:no\.?)?\s*(\d{1,2})',
            caseSensitive: false)
        .firstMatch(text);
    if (match != null) return int.tryParse(match.group(1)!);
    return null;
  }

  /// Distance in metres between two points (used for duplicates, US-55).
  static double distanceInMeters(
      double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }
}
