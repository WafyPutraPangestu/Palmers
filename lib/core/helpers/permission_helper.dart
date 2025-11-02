import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import '../utils/app_logger.dart';

class PermissionHelper {
  static Future<bool> requestLocationPermission() async {
    try {
      // Check if location services are enabled
      if (!await Geolocator.isLocationServiceEnabled()) {
        AppLogger.warning('Location services are disabled');
        return false;
      }

      // Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          AppLogger.warning('Location permission denied');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        AppLogger.warning('Location permission denied forever');
        return false;
      }

      // AppLogger.info('Location permission granted');
      return true;
    } catch (e) {
      AppLogger.error('Error requesting location permission: $e');
      return false;
    }
  }

  static Future<LocationPermissionStatus> getLocationPermissionStatus() async {
    try {
      // Check if location services are enabled
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationPermissionStatus.serviceDisabled;
      }

      // Check permission status
      final permission = await Geolocator.checkPermission();

      switch (permission) {
        case LocationPermission.denied:
          return LocationPermissionStatus.denied;
        case LocationPermission.deniedForever:
          return LocationPermissionStatus.deniedForever;
        case LocationPermission.whileInUse:
        case LocationPermission.always:
          return LocationPermissionStatus.granted;
        default:
          return LocationPermissionStatus.unknown;
      }
    } catch (e) {
      AppLogger.error('Error getting location permission status: $e');
      return LocationPermissionStatus.unknown;
    }
  }

  static Future<void> showLocationPermissionDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Izin Lokasi Diperlukan'),
          content: const Text(
            'Aplikasi memerlukan akses lokasi untuk menentukan alamat Anda secara otomatis. '
            'Silakan berikan izin lokasi di pengaturan aplikasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Nanti'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Buka Pengaturan'),
            ),
          ],
        );
      },
    );
  }

  static Future<void> showLocationServiceDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Layanan Lokasi Nonaktif'),
          content: const Text(
            'Layanan lokasi pada perangkat Anda dinonaktifkan. '
            'Silakan aktifkan layanan lokasi untuk menggunakan fitur ini.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Nanti'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Geolocator.openLocationSettings();
              },
              child: const Text('Buka Pengaturan'),
            ),
          ],
        );
      },
    );
  }

  static String getLocationPermissionMessage(LocationPermissionStatus status) {
    switch (status) {
      case LocationPermissionStatus.granted:
        return 'Izin lokasi diberikan';
      case LocationPermissionStatus.denied:
        return 'Izin lokasi ditolak';
      case LocationPermissionStatus.deniedForever:
        return 'Izin lokasi ditolak permanen. Silakan berikan izin di pengaturan aplikasi.';
      case LocationPermissionStatus.serviceDisabled:
        return 'Layanan lokasi dinonaktifkan. Silakan aktifkan di pengaturan perangkat.';
      case LocationPermissionStatus.unknown:
        return 'Status izin lokasi tidak diketahui';
    }
  }

  static Future<bool> handleLocationPermission(BuildContext context) async {
    final status = await getLocationPermissionStatus();

    switch (status) {
      case LocationPermissionStatus.granted:
        return true;

      case LocationPermissionStatus.denied:
        return await requestLocationPermission();

      case LocationPermissionStatus.deniedForever:
        await showLocationPermissionDialog(context);
        return false;

      case LocationPermissionStatus.serviceDisabled:
        await showLocationServiceDialog(context);
        return false;

      case LocationPermissionStatus.unknown:
        return false;
    }
  }

  // Camera permission methods (for future use)
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting camera permission: $e');
      return false;
    }
  }

  // Storage permission methods (for future use)
  static Future<bool> requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting storage permission: $e');
      return false;
    }
  }

  // Photo permission for newer Android versions
  static Future<bool> requestPhotoPermission() async {
    try {
      final status = await Permission.photos.request();
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting photo permission: $e');
      return false;
    }
  }

  // Check multiple permissions at once
  static Future<Map<Permission, PermissionStatus>> checkMultiplePermissions(
    List<Permission> permissions,
  ) async {
    try {
      return await permissions.request();
    } catch (e) {
      AppLogger.error('Error checking multiple permissions: $e');
      return {};
    }
  }

  // Generic permission dialog
  static Future<void> showPermissionDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Buka Pengaturan',
    String cancelText = 'Nanti',
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(cancelText),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: Text(confirmText),
            ),
          ],
        );
      },
    );
  }
}

enum LocationPermissionStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unknown,
}
