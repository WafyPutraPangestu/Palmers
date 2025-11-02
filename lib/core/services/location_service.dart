import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:palmers/core/helpers/permission_helper.dart';
import '../utils/app_logger.dart';
import '../errors/app_error.dart';

class LocationService {
  static const LocationSettings _locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  /// Get current position with permission handling
  static Future<LatLng> getCurrentPosition() async {
    try {
      // Check and request permission
      final hasPermission = await PermissionHelper.requestLocationPermission();
      if (!hasPermission) {
        throw LocationError.permissionDenied();
      }

      // Get position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _locationSettings,
      );

      // AppLogger.info(
      //   'Current position obtained: ${position.latitude}, ${position.longitude}',
      // );
      return LatLng(position.latitude, position.longitude);
    } on LocationServiceDisabledException {
      throw LocationError.serviceDisabled();
    } on PermissionDeniedException {
      throw LocationError.permissionDenied();
    } catch (e) {
      AppLogger.error('Error getting current position: $e');
      throw LocationError(
        message: 'Gagal mendapatkan lokasi saat ini',
        code: 'GET_POSITION_FAILED',
      );
    }
  }

  /// Get last known position
  static Future<LatLng?> getLastKnownPosition() async {
    try {
      final position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        // AppLogger.info(
        //   'Last known position: ${position.latitude}, ${position.longitude}',
        // );
        return LatLng(position.latitude, position.longitude);
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting last known position: $e');
      return null;
    }
  }

  /// Convert coordinates to address
  static Future<List<Placemark>> getAddressFromCoordinates(
    LatLng position,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        throw LocationError(
          message: 'Alamat tidak ditemukan untuk koordinat ini',
          code: 'NO_ADDRESS_FOUND',
        );
      }

      // AppLogger.info('Address found for coordinates: ${placemarks.first.name}');
      return placemarks;
    } catch (e) {
      AppLogger.error('Error reverse geocoding: $e');
      throw LocationError(
        message: 'Gagal mendapatkan alamat dari koordinat',
        code: 'REVERSE_GEOCODING_FAILED',
      );
    }
  }

  /// Convert address to coordinates
  static Future<List<Location>> getCoordinatesFromAddress(
    String address,
  ) async {
    try {
      if (address.trim().isEmpty) {
        throw LocationError(
          message: 'Alamat tidak boleh kosong',
          code: 'EMPTY_ADDRESS',
        );
      }

      // Add Indonesia to improve search results
      final searchAddress = address.contains('Indonesia')
          ? address
          : '$address, Indonesia';

      final locations = await locationFromAddress(searchAddress);

      if (locations.isEmpty) {
        throw LocationError(
          message: 'Lokasi tidak ditemukan untuk alamat: $address',
          code: 'NO_LOCATION_FOUND',
        );
      }

      // AppLogger.info(
      //   'Coordinates found for address: ${locations.first.latitude}, ${locations.first.longitude}',
      // );
      return locations;
    } catch (e) {
      AppLogger.error('Error geocoding address: $e');
      if (e is LocationError) {
        rethrow;
      }
      throw LocationError(
        message: 'Gagal mencari lokasi dari alamat',
        code: 'GEOCODING_FAILED',
      );
    }
  }

  /// Calculate distance between two points
  static double calculateDistance(LatLng start, LatLng end) {
    return Geolocator.distanceBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
  }

  /// Calculate bearing between two points
  static double calculateBearing(LatLng start, LatLng end) {
    return Geolocator.bearingBetween(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
  }

  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Format address from placemark
  static String formatAddressFromPlacemark(Placemark placemark) {
    final addressParts = <String>[];

    if (placemark.name?.isNotEmpty == true) {
      addressParts.add(placemark.name!);
    }
    if (placemark.street?.isNotEmpty == true &&
        placemark.street != placemark.name) {
      addressParts.add(placemark.street!);
    }
    if (placemark.subLocality?.isNotEmpty == true) {
      addressParts.add(placemark.subLocality!);
    }
    if (placemark.locality?.isNotEmpty == true) {
      addressParts.add(placemark.locality!);
    }
    if (placemark.subAdministrativeArea?.isNotEmpty == true) {
      addressParts.add(placemark.subAdministrativeArea!);
    }
    if (placemark.administrativeArea?.isNotEmpty == true) {
      addressParts.add(placemark.administrativeArea!);
    }
    if (placemark.country?.isNotEmpty == true) {
      addressParts.add(placemark.country!);
    }

    return addressParts.join(', ');
  }

  /// Extract city from placemark
  static String extractCityFromPlacemark(Placemark placemark) {
    String city =
        placemark.subAdministrativeArea ??
        placemark.locality ??
        placemark.administrativeArea ??
        '';

    // Clean up city name (remove "Kota" or "Kabupaten" prefix)
    return city
        .replaceAll(RegExp(r'^Kota\s+', caseSensitive: false), '')
        .replaceAll(RegExp(r'^Kabupaten\s+', caseSensitive: false), '');
  }

  /// Extract state/province from placemark
  static String extractStateFromPlacemark(Placemark placemark) {
    return placemark.administrativeArea ?? '';
  }

  /// Get detailed address information from placemark
  static Map<String, String> getDetailedAddressFromPlacemark(
    Placemark placemark,
  ) {
    return {
      'name': placemark.name ?? '',
      'street': placemark.street ?? '',
      'subLocality': placemark.subLocality ?? '',
      'locality': placemark.locality ?? '',
      'city': extractCityFromPlacemark(placemark),
      'state': extractStateFromPlacemark(placemark),
      'postalCode': placemark.postalCode ?? '',
      'country': placemark.country ?? '',
      'formattedAddress': formatAddressFromPlacemark(placemark),
    };
  }

  /// Validate coordinates
  static bool isValidCoordinates(double latitude, double longitude) {
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Check if coordinates are in Indonesia (rough boundaries)
  static bool isInIndonesia(LatLng position) {
    // Indonesia rough boundaries
    const double minLat = -11.0;
    const double maxLat = 6.0;
    const double minLng = 95.0;
    const double maxLng = 141.0;

    return position.latitude >= minLat &&
        position.latitude <= maxLat &&
        position.longitude >= minLng &&
        position.longitude <= maxLng;
  }

  /// Get default Indonesia location (Jakarta)
  static LatLng getDefaultIndonesiaLocation() {
    return const LatLng(-6.2088, 106.8456); // Jakarta
  }

  /// Stream current position (for real-time tracking)
  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(locationSettings: _locationSettings);
  }

  /// Get current position with fallback to last known position
  static Future<LatLng> getCurrentPositionWithFallback() async {
    try {
      // Try to get current position
      return await getCurrentPosition();
    } catch (e) {
      AppLogger.warning(
        'Failed to get current position, trying last known position',
      );

      // Fallback to last known position
      final lastKnown = await getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }

      // Final fallback to default Indonesia location
      AppLogger.warning('Using default Indonesia location');
      return getDefaultIndonesiaLocation();
    }
  }
}
