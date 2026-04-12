// ============================================================
// services/location_service.dart - Localisation GPS réelle
// ============================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Résultat de la localisation
class ResultatLocalisation {
  final double latitude;
  final double longitude;
  final double precision; // en mètres
  final bool estReelle; // true = GPS réel, false = position par défaut

  ResultatLocalisation({
    required this.latitude,
    required this.longitude,
    required this.precision,
    required this.estReelle,
  });
}

/// Service de géolocalisation GPS réelle
class LocationService {

  // Position par défaut : Avenue Mohammed V, Rabat
  static const double _latDefaut = 34.0209;
  static const double _lngDefaut = -6.8343;

  // Stream pour les mises à jour continues de position
  static StreamSubscription<Position>? _streamPosition;
  static Function(ResultatLocalisation)? _onPositionUpdate;

  // ── Obtenir la position actuelle ────────────────────────────
  static Future<ResultatLocalisation> obtenirPosition() async {
    // Sur le web (Chrome), geolocator utilise l'API du navigateur
    try {
      // Vérifier si le service GPS est activé
      final serviceActif = await Geolocator.isLocationServiceEnabled();
      if (!serviceActif) {
        debugPrint('⚠️ GPS désactivé — utilisation position Rabat');
        return _positionDefaut();
      }

      // Vérifier et demander les permissions
      final permission = await _verifierPermissions();
      if (!permission) {
        debugPrint('⚠️ Permission GPS refusée — utilisation position Rabat');
        return _positionDefaut();
      }

      // Obtenir la position réelle
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      debugPrint('✅ GPS réel : ${position.latitude}, ${position.longitude}');
      return ResultatLocalisation(
        latitude: position.latitude,
        longitude: position.longitude,
        precision: position.accuracy,
        estReelle: true,
      );

    } catch (e) {
      debugPrint('❌ Erreur GPS : $e — fallback Rabat');
      return _positionDefaut();
    }
  }

  // ── Suivi continu de la position ────────────────────────────
  static void demarrerSuivi(Function(ResultatLocalisation) onUpdate) {
    _onPositionUpdate = onUpdate;
    _streamPosition?.cancel();

    const parametres = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // mise à jour tous les 10 mètres
    );

    _streamPosition = Geolocator.getPositionStream(
      locationSettings: parametres,
    ).listen(
      (position) {
        final resultat = ResultatLocalisation(
          latitude: position.latitude,
          longitude: position.longitude,
          precision: position.accuracy,
          estReelle: true,
        );
        _onPositionUpdate?.call(resultat);
      },
      onError: (e) {
        debugPrint('❌ Erreur stream GPS : $e');
      },
    );
  }

  // ── Arrêter le suivi ────────────────────────────────────────
  static void arreterSuivi() {
    _streamPosition?.cancel();
    _streamPosition = null;
  }

  // ── Calculer la distance entre deux points ──────────────────
  static double calculerDistance(
    double lat1, double lng1,
    double lat2, double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }

  // ── Trier les stations par distance réelle ──────────────────
  static List<T> trierParDistance<T>(
    List<T> elements,
    double latUser,
    double lngUser,
    double Function(T) getLat,
    double Function(T) getLng,
  ) {
    final copie = List<T>.from(elements);
    copie.sort((a, b) {
      final distA = calculerDistance(latUser, lngUser, getLat(a), getLng(a));
      final distB = calculerDistance(latUser, lngUser, getLat(b), getLng(b));
      return distA.compareTo(distB);
    });
    return copie;
  }

  // ── Vérification des permissions ────────────────────────────
  static Future<bool> _verifierPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission == LocationPermission.whileInUse ||
           permission == LocationPermission.always;
  }

  // ── Position par défaut (Rabat centre) ──────────────────────
  static ResultatLocalisation _positionDefaut() {
    return ResultatLocalisation(
      latitude: _latDefaut,
      longitude: _lngDefaut,
      precision: 0,
      estReelle: false,
    );
  }
}