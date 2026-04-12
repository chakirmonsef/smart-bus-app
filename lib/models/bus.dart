// ============================================================
// models/bus.dart - Modèle de données pour un bus
// ============================================================

/// Représente un bus dans le système SmartBus
class Bus {
  final String id;
  final String name;
  final String ligne;
  final int tempsArrivee; // en minutes
  final int capaciteMax;
  final int passagersActuels;
  final String statut; // 'à l'heure', 'en retard', 'annulé'
  final double latitude;
  final double longitude;
  final String direction;
  final List<String> arrets;

  Bus({
    required this.id,
    required this.name,
    required this.ligne,
    required this.tempsArrivee,
    required this.capaciteMax,
    required this.passagersActuels,
    required this.statut,
    required this.latitude,
    required this.longitude,
    required this.direction,
    required this.arrets,
  });

  /// Calcule le taux de remplissage (0.0 à 1.0)
  double get tauxRemplissage => passagersActuels / capaciteMax;

  /// Retourne le niveau de confort
  String get niveauConfort {
    if (tauxRemplissage < 0.4) return 'Très confortable';
    if (tauxRemplissage < 0.6) return 'Confortable';
    if (tauxRemplissage < 0.8) return 'Modéré';
    if (tauxRemplissage < 0.95) return 'Bondé';
    return 'Complet';
  }

  /// Score de recommandation (plus petit = meilleur)
  double get score {
    // Formule : temps × (1 + taux de remplissage)
    // Un bus vide arrivant dans 7 min peut être meilleur
    // qu'un bus plein arrivant dans 3 min
    return tempsArrivee * (1 + tauxRemplissage);
  }

  /// Retourne une copie du bus avec des valeurs mises à jour
  Bus copyWith({
    int? tempsArrivee,
    int? passagersActuels,
    double? latitude,
    double? longitude,
  }) {
    return Bus(
      id: id,
      name: name,
      ligne: ligne,
      tempsArrivee: tempsArrivee ?? this.tempsArrivee,
      capaciteMax: capaciteMax,
      passagersActuels: passagersActuels ?? this.passagersActuels,
      statut: statut,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      direction: direction,
      arrets: arrets,
    );
  }
}