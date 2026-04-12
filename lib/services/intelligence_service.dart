// ============================================================
// services/intelligence_service.dart - Logique de recommandation
// ============================================================

import '../models/bus.dart';
import '../models/station.dart';
import '../models/trajet.dart';

/// Service d'intelligence artificielle (simulée)
/// Choisit le meilleur bus selon plusieurs critères
class IntelligenceService {

  // ─── Algorithme principal de recommandation ─────────────────
  /// Analyse plusieurs bus et retourne le meilleur trajet
  static Trajet recommanderTrajet({
    required String depart,
    required String destination,
    required List<Bus> busDisponibles,
    required Station station,
  }) {
    // Étape 1 : Trier les bus par score
    final busClasses = _classerBus(busDisponibles);

    // Étape 2 : Sélectionner le meilleur
    final meilleurBus = busClasses.first;
    final busAlternatif = busClasses.length > 1 ? busClasses[1] : null;

    // Étape 3 : Générer la raison de la recommandation
    final raison = _genererRaison(meilleurBus, busAlternatif);

    // Étape 4 : Calculer le temps total
    final tempsTotal = meilleurBus.tempsArrivee + _calculerTempsParcours(destination);

    return Trajet(
      depart: depart,
      destination: destination,
      busRecommande: meilleurBus,
      busAlternatif: busAlternatif,
      stationDepart: station,
      tempsTotal: tempsTotal,
      raison: raison,
    );
  }

  // ─── Comparaison des bus ────────────────────────────────────
  /// Retourne une liste de comparaisons pour l'affichage
  static List<ComparaisonBus> comparerBus(List<Bus> bus) {
    final busClasses = _classerBus(bus);

    return busClasses.asMap().entries.map((entry) {
      final rang = entry.key + 1;
      final b = entry.value;

      return ComparaisonBus(
        bus: b,
        rang: rang,
        avantage: _getAvantage(b, rang),
        inconvenient: _getInconvenient(b, rang),
      );
    }).toList();
  }

  // ─── Méthodes privées ───────────────────────────────────────

  /// Classe les bus du meilleur au moins bon
  /// Formule : score = temps × (1 + taux_remplissage)
  /// Exemple :
  ///   Bus A : 3 min, 96% plein  → score = 3 × 1.96 = 5.88
  ///   Bus B : 7 min, 24% plein  → score = 7 × 1.24 = 8.68
  ///   → Bus A est recommandé malgré la foule (arrivée très rapide)
  static List<Bus> _classerBus(List<Bus> bus) {
    final copie = List<Bus>.from(bus);
    copie.sort((a, b) => a.score.compareTo(b.score));
    return copie;
  }

  /// Génère un message d'explication humain
  static String _genererRaison(Bus meilleur, Bus? alternatif) {
    if (alternatif == null) {
      return 'Seul bus disponible pour ce trajet.';
    }

    final diffTemps = alternatif.tempsArrivee - meilleur.tempsArrivee;
    final meilleurConfort = meilleur.niveauConfort;
    final alternConfort = alternatif.niveauConfort;

    // Cas 1 : Le meilleur est plus rapide ET plus confortable
    if (meilleur.tempsArrivee < alternatif.tempsArrivee &&
        meilleur.tauxRemplissage < alternatif.tauxRemplissage) {
      return 'Prenez le ${meilleur.name} : plus rapide (+${diffTemps}min) et $meilleurConfort.';
    }

    // Cas 2 : Le meilleur est plus rapide mais moins confortable
    if (meilleur.tempsArrivee < alternatif.tempsArrivee &&
        meilleur.tauxRemplissage > alternatif.tauxRemplissage) {
      return 'Prenez le ${meilleur.name} pour un trajet plus rapide (arrive dans ${meilleur.tempsArrivee} min). Si vous préférez le confort, attendez le ${alternatif.name}.';
    }

    // Cas 3 : Le meilleur est plus lent mais bien meilleur confort
    if (meilleur.tempsArrivee > alternatif.tempsArrivee &&
        meilleur.tauxRemplissage < alternatif.tauxRemplissage) {
      return 'Prenez le ${meilleur.name} pour un trajet plus confortable ($meilleurConfort). Attente supplémentaire : ${diffTemps}min.';
    }

    // Cas 4 : Scores très proches
    return 'Prenez le ${meilleur.name} : meilleur équilibre temps/confort (${meilleurConfort}).';
  }

  /// Décrit l'avantage principal d'un bus
  static String _getAvantage(Bus bus, int rang) {
    if (rang == 1) {
      if (bus.tauxRemplissage < 0.5) return '✅ Très confortable';
      if (bus.tempsArrivee <= 3) return '⚡ Arrive très vite';
      return '✅ Meilleur score global';
    }
    if (bus.tempsArrivee <= 5) return '⚡ Arrivée rapide';
    if (bus.tauxRemplissage < 0.4) return '😌 Très confortable';
    return '🔄 Alternative viable';
  }

  /// Décrit l'inconvénient principal d'un bus
  static String _getInconvenient(Bus bus, int rang) {
    if (bus.tauxRemplissage > 0.85) return '😰 Très bondé';
    if (bus.tempsArrivee > 10) return '⏰ Attente longue';
    if (bus.tauxRemplissage > 0.6) return '👥 Assez chargé';
    if (bus.tempsArrivee > 7) return '⏳ Attente modérée';
    return '—';
  }

  /// Estime le temps de parcours selon la destination (simulé)
  static int _calculerTempsParcours(String destination) {
    final temps = {
      'gare': 15,
      'université': 20,
      'aéroport': 45,
      'médina': 25,
      'plage': 30,
      'hôpital': 18,
      'stade': 22,
    };

    final destLower = destination.toLowerCase();
    for (final entry in temps.entries) {
      if (destLower.contains(entry.key)) return entry.value;
    }
    return 20; // valeur par défaut
  }
}