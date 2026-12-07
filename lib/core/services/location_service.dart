import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationFetchResult {
  final LatLng location;
  final bool isRealGps;

  const LocationFetchResult({
    required this.location,
    required this.isRealGps,
  });
}

class LocationService {
  static const LatLng defaultLocation = LatLng(30.0444, 31.2357);

  Future<LocationFetchResult> fetchLocationWithStatus() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationFetchResult(
          location: defaultLocation,
          isRealGps: false,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationFetchResult(
            location: defaultLocation,
            isRealGps: false,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationFetchResult(
          location: defaultLocation,
          isRealGps: false,
        );
      }

      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
        return LocationFetchResult(
          location: LatLng(position.latitude, position.longitude),
          isRealGps: true,
        );
      } catch (_) {
        if (!kIsWeb) {
          final lastKnown = await Geolocator.getLastKnownPosition();
          if (lastKnown != null) {
            return LocationFetchResult(
              location: LatLng(lastKnown.latitude, lastKnown.longitude),
              isRealGps: true,
            );
          }
        }
        return const LocationFetchResult(
          location: defaultLocation,
          isRealGps: false,
        );
      }
    } catch (_) {
      return const LocationFetchResult(
        location: defaultLocation,
        isRealGps: false,
      );
    }
  }

  Future<LatLng> getCurrentLocation() async {
    final result = await fetchLocationWithStatus();
    return result.location;
  }

  Future<void> openLocationSettingsIfNeeded() async {
    if (kIsWeb) return;
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    }
  }

  Stream<bool> watchLocationServiceStatus() {
    if (kIsWeb) return const Stream<bool>.empty();
    try {
      return Geolocator.getServiceStatusStream()
          .map((status) => status == ServiceStatus.enabled);
    } catch (_) {
      return const Stream<bool>.empty();
    }
  }

  double calculateDistanceInMeters(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }
}
