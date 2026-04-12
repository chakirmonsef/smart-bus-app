// ============================================================
// services/data_service.dart - Données simulées (fausses données)
// ============================================================

import 'dart:math';
import '../models/bus.dart';
import '../models/station.dart';

/// Service qui fournit les données simulées de l'application
/// Remplace une vraie API dans cette démo
class DataService {
  static final Random _random = Random();

  // ─── Données des stations ───────────────────────────────────
  static List<Station> getStationsProches() {
    return [
      Station(
        id: 'S1',
        nom: 'Avenue Mohammed V',
        latitude: 33.9716,
        longitude: -6.8498,
        distanceMetres: 150,
        lignes: ['Bus 1', 'Bus 4', 'Bus 7'],
        busProchains: getBusPourStation('S1'),
      ),
      Station(
        id: 'S2',
        nom: 'Place de la Gare',
        latitude: 33.9730,
        longitude: -6.8510,
        distanceMetres: 320,
        lignes: ['Bus 2', 'Bus 5'],
        busProchains: getBusPourStation('S2'),
      ),
      Station(
        id: 'S3',
        nom: 'Université Hassan II',
        latitude: 33.9700,
        longitude: -6.8480,
        distanceMetres: 480,
        lignes: ['Bus 3', 'Bus 6', 'Bus 8'],
        busProchains: getBusPourStation('S3'),
      ),
      Station(
        id: 'S4',
        nom: 'Centre Commercial Anfa',
        latitude: 33.9685,
        longitude: -6.8520,
        distanceMetres: 650,
        lignes: ['Bus 1', 'Bus 9'],
        busProchains: getBusPourStation('S4'),
      ),
      Station(
        id: 'S5',
        nom: 'Hôpital Ibn Sina',
        latitude: 33.9750,
        longitude: -6.8470,
        distanceMetres: 820,
        lignes: ['Bus 2', 'Bus 4'],
        busProchains: getBusPourStation('S5'),
      ),
    ];
  }

  // ─── Données des bus pour une station ──────────────────────
  static List<Bus> getBusPourStation(String stationId) {
    // Génère 2-3 bus avec des données légèrement aléatoires
    final List<Map<String, dynamic>> configs = {
      'S1': [
        {'id': 'B1', 'nom': 'Bus 1', 'ligne': 'L1', 'temps': 3, 'passagers': 48, 'cap': 50},
        {'id': 'B4', 'nom': 'Bus 4', 'ligne': 'L4', 'temps': 7, 'passagers': 12, 'cap': 50},
        {'id': 'B7', 'nom': 'Bus 7', 'ligne': 'L7', 'temps': 12, 'passagers': 5, 'cap': 40},
      ],
      'S2': [
        {'id': 'B2', 'nom': 'Bus 2', 'ligne': 'L2', 'temps': 5, 'passagers': 35, 'cap': 50},
        {'id': 'B5', 'nom': 'Bus 5', 'ligne': 'L5', 'temps': 9, 'passagers': 8, 'cap': 45},
      ],
      'S3': [
        {'id': 'B3', 'nom': 'Bus 3', 'ligne': 'L3', 'temps': 4, 'passagers': 42, 'cap': 50},
        {'id': 'B6', 'nom': 'Bus 6', 'ligne': 'L6', 'temps': 8, 'passagers': 20, 'cap': 50},
        {'id': 'B8', 'nom': 'Bus 8', 'ligne': 'L8', 'temps': 15, 'passagers': 3, 'cap': 40},
      ],
      'S4': [
        {'id': 'B1B', 'nom': 'Bus 1', 'ligne': 'L1', 'temps': 6, 'passagers': 30, 'cap': 50},
        {'id': 'B9', 'nom': 'Bus 9', 'ligne': 'L9', 'temps': 11, 'passagers': 15, 'cap': 45},
      ],
      'S5': [
        {'id': 'B2B', 'nom': 'Bus 2', 'ligne': 'L2', 'temps': 2, 'passagers': 44, 'cap': 50},
        {'id': 'B4B', 'nom': 'Bus 4', 'ligne': 'L4', 'temps': 10, 'passagers': 7, 'cap': 50},
      ],
    }[stationId] ?? [];

    return configs.map((c) => Bus(
      id: c['id'],
      name: c['nom'],
      ligne: c['ligne'],
      tempsArrivee: c['temps'] + _random.nextInt(2), // ±1 min aléatoire
      capaciteMax: c['cap'],
      passagersActuels: (c['passagers'] + _random.nextInt(5) - 2).clamp(0, c['cap']),
      statut: _random.nextDouble() > 0.15 ? 'À l\'heure' : 'En retard',
      latitude: 33.97 + _random.nextDouble() * 0.01,
      longitude: -6.85 + _random.nextDouble() * 0.01,
      direction: _getDirection(c['ligne']),
      arrets: _getArrets(c['ligne']),
    )).toList();
  }

  // ─── Destinations populaires ────────────────────────────────
  static List<String> getDestinationsPopulaires() {
    return [
      'Gare Centrale',
      'Université Hassan II',
      'Centre Commercial',
      'Aéroport Mohammed V',
      'Médina Historique',
      'Plage Ain Diab',
      'Hôpital Ibn Sina',
      'Stade Mohammed V',
      'Place des Nations',
      'Parc de la Ligue Arabe',
    ];
  }

  // ─── Helpers privés ────────────────────────────────────────
  static String _getDirection(String ligne) {
    final directions = {
      'L1': 'Vers Centre-Ville',
      'L2': 'Vers Gare',
      'L3': 'Vers Université',
      'L4': 'Vers Ain Diab',
      'L5': 'Vers Médina',
      'L6': 'Vers Aéroport',
      'L7': 'Vers Corniche',
      'L8': 'Vers Hay Hassani',
      'L9': 'Vers Sidi Bernoussi',
    };
    return directions[ligne] ?? 'Direction inconnue';
  }

  static List<String> _getArrets(String ligne) {
    final arrets = {
      'L1': ['Avenue Mohammed V', 'Place Nations', 'Centre-Ville', 'Gare', 'Medina'],
      'L2': ['Place Gare', 'Université', 'Hôpital', 'Stade', 'Ain Diab'],
      'L3': ['Université', 'Bibliothèque', 'Campus', 'Résidences', 'Terminus'],
      'L4': ['Place Anfa', 'Corniche', 'Ain Diab', 'Plage', 'Marina'],
      'L5': ['Médina', 'Derb Sultan', 'Hay Mohammadi', 'Sidi Moumen', 'Terminus'],
      'L6': ['Centre', 'Zone Industrielle', 'Aéroport T1', 'Aéroport T2', 'Terminus'],
      'L7': ['Corniche', 'Phare', 'Hôtels', 'Plage Privée', 'El Jadida'],
      'L8': ['Hay Hassani', 'Marché', 'Mosquée', 'École', 'Terminus'],
      'L9': ['Sidi Bernoussi', 'Zone Franche', 'Port', 'Médina', 'Centre'],
    };
    return arrets[ligne] ?? ['Départ', 'Arrêt 1', 'Arrêt 2', 'Terminus'];
  }

  /// Simule une mise à jour GPS du bus (mouvement simulé)
  static Map<String, double> simulerPositionGPS(Bus bus, int secondes) {
    final vitesse = 0.0001; // degrés par seconde
    return {
      'lat': bus.latitude + vitesse * secondes,
      'lng': bus.longitude + vitesse * secondes * 0.5,
    };
  }
}