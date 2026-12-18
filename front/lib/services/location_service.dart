import 'package:geolocator/geolocator.dart';

import '../models/models.dart';

/// Position de démonstration : carrefour de l'Étoile Rouge, Cotonou.
const demoPosition = GeoPoint(6.3727, 2.4088);

/// Lit la position GPS de l'appareil.
class LocationService {
  const LocationService();

  /// Renvoie la position, ou lève une [LocationUnavailable] avec un message lisible.
  Future<GeoPoint> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationUnavailable(
        'La localisation est désactivée sur l’appareil.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable('Autorisation de localisation refusée.');
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GeoPoint(p.latitude, p.longitude);
  }
}

class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);
  final String message;

  @override
  String toString() => message;
}
