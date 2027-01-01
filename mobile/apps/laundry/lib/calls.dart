import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialer with a number. Replaced in tests.
final callProvider = Provider<Future<void> Function(String phone)>(
  (ref) =>
      (phone) => launchUrl(Uri(scheme: 'tel', path: phone)),
);

/// Takes a photo, 1600 px at most, and answers where it is on the phone. Null when nobody took one.
final cameraProvider = Provider<Future<String?> Function()>(
  (ref) =>
      () async => (await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 75,
      ))?.path,
);
