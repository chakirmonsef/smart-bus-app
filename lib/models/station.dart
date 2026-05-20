// ============================================================
// models/station.dart - Modèle de données pour une station
// ============================================================

import 'bus.dart';

/// Représente une station de bus
class Station {
  final String id;
  final String nom;
  final double latitude;
  final double longitude;
  final double distanceMetres; // distance depuis l'utilisateur
  final List<String> lignes;
  List<Bus> busProchains;

  Station({
    required this.id,
    required this.nom,
    required this.latitude,
    required this.longitude,
    required this.distanceMetres,
    required this.lignes,
    this.busProchains = const [],
  });

  /// Temps de marche estimé (vitesse ~5km/h = 83m/min)
  int get tempsMarche => (distanceMetres / 83).ceil();

  /// Distance formatée pour l'affichage
  String get distanceFormatee {
    if (distanceMetres < 1000) {
      return '${distanceMetres.round()} m';
    }
    return '${(distanceMetres / 1000).toStringAsFixed(1)} km';
  }
}
