import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

/// Where the phone is, and how sure it is of it.
class Located {
  const Located(this.point, {required this.meters});

  final Point point;
  final int meters;
}

enum LocationTrouble {
  /// The position is switched off for the whole phone.
  off,

  /// Refused this time: it can be asked again.
  denied,

  /// Refused for good: only the phone's settings can change it.
  blocked,

  /// Allowed, but no position came in time, as inside a building.
  notFound,
}

class LocationException implements Exception {
  const LocationException(this.trouble);

  final LocationTrouble trouble;
}

/// The position of this phone, asked once, when the person taps the button. Never followed.
Future<Located> locatePhone() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(LocationTrouble.off);
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw const LocationException(LocationTrouble.blocked);
  }
  if (permission == LocationPermission.denied) {
    throw const LocationException(LocationTrouble.denied);
  }
  try {
    final found = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return Located(
      Point(lat: found.latitude, lng: found.longitude),
      meters: found.accuracy.ceil(),
    );
  } on TimeoutException {
    throw const LocationException(LocationTrouble.notFound);
  } on LocationServiceDisabledException {
    throw const LocationException(LocationTrouble.off);
  }
}

/// Replaced by a fixed place in tests.
final locateProvider = Provider<Future<Located> Function()>(
  (ref) => locatePhone,
);

/// Opens the page of the phone's settings that solves the trouble.
final locationSettingsProvider =
    Provider<Future<void> Function(LocationTrouble)>(
      (ref) => (trouble) async {
        if (trouble == LocationTrouble.off) {
          await Geolocator.openLocationSettings();
        } else {
          await Geolocator.openAppSettings();
        }
      },
    );
