// ============================================================
// models/trajet.dart - Résultat d'un trajet calculé
// ============================================================

import 'bus.dart';
import 'station.dart';

/// Représente un trajet recommandé
class Trajet {
  final String depart;
  final String destination;
  final Bus busRecommande;
  final Bus? busAlternatif;
  final Station stationDepart;
  final int tempsTotal; // en minutes
  final String raison; // explication de la recommandation
  final int nbCorrespondances;

  Trajet({
    required this.depart,
    required this.destination,
    required this.busRecommande,
    this.busAlternatif,
    required this.stationDepart,
    required this.tempsTotal,
    required this.raison,
    this.nbCorrespondances = 0,
  });
}

/// Résultat de la comparaison de plusieurs bus
class ComparaisonBus {
  final Bus bus;
  final int rang; // 1 = meilleur
  final String avantage;
  final String inconvenient;

  ComparaisonBus({
    required this.bus,
    required this.rang,
    required this.avantage,
    required this.inconvenient,
  });
}
