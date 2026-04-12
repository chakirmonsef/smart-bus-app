// ============================================================
// services/app_state.dart - État global avec GPS réel
// ============================================================

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/bus.dart';
import '../models/station.dart';
import '../models/trajet.dart';
import 'data_service.dart';
import 'intelligence_service.dart';
import 'notification_service.dart';
import 'location_service.dart';

class AppState extends ChangeNotifier {

  // ─── Position GPS ───────────────────────────────────────────
  String positionActuelle = 'Chargement GPS...';
  double latActuelle = 34.0209;  // Rabat par défaut
  double lngActuelle = -6.8343;
  bool gpsReel = false;          // true si GPS réel obtenu
  bool gpsChargement = false;

  // ─── Stations et bus ───────────────────────────────────────
  List<Station> stationsProches = [];
  bool chargement = false;

  // ─── Recherche ──────────────────────────────────────────────
  String? departRecherche;
  String? destinationRecherche;
  Trajet? trajetActuel;
  List<ComparaisonBus> comparaisons = [];

  // ─── Suivi en temps réel ────────────────────────────────────
  Bus? busSuivi;
  double? busLatSuivi;
  double? busLngSuivi;
  int tempsRestant = 0;
  Timer? _timerSuivi;
  Timer? _timerBus;

  // ─── Notifications ──────────────────────────────────────────
  List<Map<String, String>> notifications = [];

  // ───────────────────────────────────────────────────────────
  AppState() {
    _init();
  }

  // ─── Initialisation ────────────────────────────────────────
  Future<void> _init() async {
    // Configure les notifications
    NotificationService.setCallback((titre, message) {
      ajouterNotification(titre, message);
    });

    // Obtenir le GPS réel en premier
    await _chargerGPS();

    // Puis charger les stations (triées par distance réelle)
    chargerStationsProches();
  }

  // ─── GPS réel ──────────────────────────────────────────────
  Future<void> _chargerGPS() async {
    gpsChargement = true;
    positionActuelle = 'Obtention du GPS...';
    notifyListeners();

    // Démarre le suivi continu de position
    LocationService.demarrerSuivi((resultat) {
      latActuelle = resultat.latitude;
      lngActuelle = resultat.longitude;
      gpsReel = resultat.estReelle;

      if (resultat.estReelle) {
        positionActuelle = 'Ma position (GPS actif)';
        // Recalcule les distances des stations selon la vraie position
        _mettreAJourDistancesStations();
      } else {
        positionActuelle = 'Rabat, Avenue Mohammed V (défaut)';
      }
      notifyListeners();
    });

    // Obtenir la position initiale
    final resultat = await LocationService.obtenirPosition();
    latActuelle = resultat.latitude;
    lngActuelle = resultat.longitude;
    gpsReel = resultat.estReelle;
    positionActuelle = resultat.estReelle
        ? 'Ma position (GPS actif)'
        : 'Rabat, Avenue Mohammed V (défaut)';

    gpsChargement = false;
    notifyListeners();
  }

  // ─── Mise à jour des distances selon GPS réel ──────────────
  void _mettreAJourDistancesStations() {
    if (stationsProches.isEmpty) return;

    // Recalcule la distance réelle pour chaque station
    // et retrie par distance
    final stationsMaj = stationsProches.map((s) {
      final distanceReelle = LocationService.calculerDistance(
        latActuelle, lngActuelle,
        s.latitude, s.longitude,
      );
      return Station(
        id: s.id,
        nom: s.nom,
        latitude: s.latitude,
        longitude: s.longitude,
        distanceMetres: distanceReelle,
        lignes: s.lignes,
        busProchains: s.busProchains,
      );
    }).toList();

    // Trie par distance réelle
    stationsMaj.sort((a, b) =>
        a.distanceMetres.compareTo(b.distanceMetres));

    stationsProches = stationsMaj;
    notifyListeners();
  }

  // ─── Chargement des stations ────────────────────────────────
  Future<void> chargerStationsProches() async {
    chargement = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    // Récupère les stations et calcule la vraie distance
    final stations = DataService.getStationsProches();

    // Calcule la distance réelle depuis la position GPS
    final stationsAvecDistance = stations.map((s) {
      final distanceReelle = LocationService.calculerDistance(
        latActuelle, lngActuelle,
        s.latitude, s.longitude,
      );
      return Station(
        id: s.id,
        nom: s.nom,
        latitude: s.latitude,
        longitude: s.longitude,
        distanceMetres: distanceReelle,
        lignes: s.lignes,
        busProchains: s.busProchains,
      );
    }).toList();

    // Trie par distance croissante
    stationsAvecDistance.sort((a, b) =>
        a.distanceMetres.compareTo(b.distanceMetres));

    stationsProches = stationsAvecDistance;
    chargement = false;
    notifyListeners();
  }

  // ─── Recherche de trajet ────────────────────────────────────
  Future<void> rechercherTrajet(String depart, String destination) async {
    departRecherche = depart;
    destinationRecherche = destination;
    chargement = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));

    if (stationsProches.isNotEmpty) {
      final station = stationsProches.first;
      final bus = station.busProchains;

      if (bus.isNotEmpty) {
        trajetActuel = IntelligenceService.recommanderTrajet(
          depart: depart,
          destination: destination,
          busDisponibles: bus,
          station: station,
        );
        comparaisons = IntelligenceService.comparerBus(bus);
      }
    }

    chargement = false;
    notifyListeners();
  }

  // ─── Suivi en temps réel ────────────────────────────────────
  void commencerSuivi(Bus bus) {
    busSuivi = bus;
    busLatSuivi = bus.latitude;
    busLngSuivi = bus.longitude;
    tempsRestant = bus.tempsArrivee;
    notifyListeners();

    NotificationService.surveillerBus(bus);

    _timerSuivi?.cancel();
    _timerSuivi = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (tempsRestant > 0) {
        tempsRestant--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });

    // Simule le mouvement du bus vers l'arrêt
    _timerBus?.cancel();
    _timerBus = Timer.periodic(const Duration(seconds: 5), (_) {
      if (busSuivi != null) {
        final pos = DataService.simulerPositionGPS(busSuivi!, tempsRestant * 10);
        busLatSuivi = pos['lat'];
        busLngSuivi = pos['lng'];
        notifyListeners();
      }
    });
  }

  void arreterSuivi() {
    _timerSuivi?.cancel();
    _timerBus?.cancel();
    busSuivi = null;
    busLatSuivi = null;
    busLngSuivi = null;
    NotificationService.arreter();
    notifyListeners();
  }

  // ─── Notifications ──────────────────────────────────────────
  void ajouterNotification(String titre, String message) {
    final now = DateTime.now();
    notifications.insert(0, {
      'titre': titre,
      'message': message,
      'heure': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
    });
    if (notifications.length > 20) notifications.removeLast();
    notifyListeners();
  }

  void effacerNotifications() {
    notifications.clear();
    notifyListeners();
  }

  // ─── Actualiser le GPS manuellement ────────────────────────
  Future<void> actualiserGPS() async {
    await _chargerGPS();
    await chargerStationsProches();
  }

  @override
  void dispose() {
    _timerSuivi?.cancel();
    _timerBus?.cancel();
    LocationService.arreterSuivi();
    NotificationService.arreter();
    super.dispose();
  }
}