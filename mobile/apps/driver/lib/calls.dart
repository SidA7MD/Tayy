import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialer with a number. Replaced in tests.
final callProvider = Provider<Future<void> Function(String phone)>(
  (ref) =>
      (phone) => launchUrl(Uri(scheme: 'tel', path: phone)),
);

/// Opens Google Maps with the way to a place. Replaced in tests.
final directionsProvider =
    Provider<Future<void> Function(double lat, double lng)>(
      (ref) =>
          (lat, lng) => launchUrl(
            Uri.https('www.google.com', '/maps/dir/', {
              'api': '1',
              'destination': '$lat,$lng',
              'travelmode': 'driving',
            }),
            mode: LaunchMode.externalApplication,
          ),
    );

/// Takes a photo, 1600 px at most, and answers where it is on the phone. Null when the driver changed his mind.
final cameraProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async => (await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 75,
      ))?.path,
);
