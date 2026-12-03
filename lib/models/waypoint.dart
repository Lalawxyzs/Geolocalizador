import 'package:geolocator/geolocator.dart';

class Waypoint {
  final String nome;
  final double latitude;
  final double longitude;

  const Waypoint({
    required this.nome,
    required this.latitude,
    required this.longitude
  });

  double distanciaPara(double latitudeAtual, double longitudeAtual) {
    return Geolocator.distanceBetween(
      latitudeAtual,
      longitudeAtual,
      latitude,
      longitude
    );
  }

  double bearingPara(double latitudeAtual, double longitudeAtual) {
    final bearing = Geolocator.bearingBetween(
      latitudeAtual,
      longitudeAtual,
      latitude,
      longitude,
    );

    return (bearing + 360) % 360;
  }
}