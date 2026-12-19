import 'dart:io';

/// US-57: the "after" photo plus where it was taken.
/// It must be taken within 100 m of the report location.
class AfterPhoto {
  final File file;
  final double latitude;
  final double longitude;
  final double distanceMeters;

  const AfterPhoto({
    required this.file,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
  });
}
