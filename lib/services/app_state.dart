// ============================================================
// services/app_state.dart - État global avec GPS réel (corrigé)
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
  double latActuelle = 34.0209;
  double lngActuelle = -6.8343;
  bool gpsReel = false;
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
  // FIX: tempsRestant en secondes pour un décompte précis
  int tempsRestantSecondes = 0;
  Timer? _timerSuivi;
  Timer? _timerBus;

  // ─── Notifications ──────────────────────────────────────────
  List<Map<String, dynamic>> notifications = [];
  int _notificationsLues = 0;

  int get notificationsNonLues => (notifications.length - _notificationsLues)
      .clamp(0, notifications.length);

  // ─── Accesseur pratique (minutes) ──────────────────────────
  int get tempsRestant => (tempsRestantSecondes / 60).ceil();

  // ───────────────────────────────────────────────────────────
  AppState() {
    _init();
  }

  // ─── Initialisation ────────────────────────────────────────
  Future<void> _init() async {
    NotificationService.setCallback((titre, message) {
      ajouterNotification(titre, message);
    });
    await _chargerGPS();
    chargerStationsProches();
  }

  // ─── GPS réel ──────────────────────────────────────────────
  Future<void> _chargerGPS() async {
    gpsChargement = true;
    positionActuelle = 'Obtention du GPS...';
    notifyListeners();

    LocationService.demarrerSuivi((resultat) {
      latActuelle = resultat.latitude;
      lngActuelle = resultat.longitude;
      gpsReel = resultat.estReelle;

      if (resultat.estReelle) {
        positionActuelle = 'Ma position (GPS actif)';
        _mettreAJourDistancesStations();
      } else {
        positionActuelle = 'Rabat, Avenue Mohammed V (défaut)';
      }
      notifyListeners();
    });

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

    final stationsMaj = stationsProches.map((s) {
      final distanceReelle = LocationService.calculerDistance(
        latActuelle,
        lngActuelle,
        s.latitude,
        s.longitude,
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
    }).toList()
      ..sort((a, b) => a.distanceMetres.compareTo(b.distanceMetres));

    stationsProches = stationsMaj;
    notifyListeners();
  }

  // ─── Chargement des stations ────────────────────────────────
  Future<void> chargerStationsProches() async {
    chargement = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final stations = DataService.getStationsProches();

    final stationsAvecDistance = stations.map((s) {
      final distanceReelle = LocationService.calculerDistance(
        latActuelle,
        lngActuelle,
        s.latitude,
        s.longitude,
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
    }).toList()
      ..sort((a, b) => a.distanceMetres.compareTo(b.distanceMetres));

    stationsProches = stationsAvecDistance;
    chargement = false;
    notifyListeners();
  }

  // ─── Recherche de trajet ────────────────────────────────────
  Future<void> rechercherTrajet(String depart, String destination) async {
    departRecherche = depart;
    destinationRecherche = destination;
    chargement = true;
    trajetActuel = null;
    comparaisons = [];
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
    // FIX: Arrêter tout suivi précédent proprement
    arreterSuivi();

    busSuivi = bus;
    busLatSuivi = bus.latitude;
    busLngSuivi = bus.longitude;
    // FIX: Convertir les minutes en secondes pour un décompte précis
    tempsRestantSecondes = bus.tempsArrivee * 60;
    notifyListeners();

    NotificationService.surveillerBus(bus);

    // FIX: Décrémenter chaque seconde (pas chaque minute)
    _timerSuivi = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (tempsRestantSecondes > 0) {
        tempsRestantSecondes--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });

    // Simule le mouvement du bus vers l'arrêt de l'utilisateur
    _timerBus = Timer.periodic(const Duration(seconds: 5), (_) {
      if (busSuivi != null) {
        // FIX: Le bus se déplace vers la position de l'utilisateur
        final pos = DataService.simulerPositionVersUtilisateur(
          busSuivi!,
          latActuelle,
          lngActuelle,
          tempsRestantSecondes,
        );
        busLatSuivi = pos['lat'];
        busLngSuivi = pos['lng'];
        notifyListeners();
      }
    });
  }

  void arreterSuivi() {
    _timerSuivi?.cancel();
    _timerBus?.cancel();
    _timerSuivi = null;
    _timerBus = null;
    busSuivi = null;
    busLatSuivi = null;
    busLngSuivi = null;
    tempsRestantSecondes = 0;
    NotificationService.arreter();
    notifyListeners();
  }

  // ─── Notifications ──────────────────────────────────────────
  void ajouterNotification(String titre, String message) {
    final now = DateTime.now();
    notifications.insert(0, {
      'titre': titre,
      'message': message,
      'heure':
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      'lue': false,
    });
    if (notifications.length > 20) notifications.removeLast();
    notifyListeners();
  }

  void marquerNotificationsLues() {
    _notificationsLues = notifications.length;
    notifyListeners();
  }

  void effacerNotifications() {
    notifications.clear();
    _notificationsLues = 0;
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
