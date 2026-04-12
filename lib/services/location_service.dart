// ============================================================
// services/location_service.dart - Compatible geolocator ^12
// ============================================================

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class ResultatLocalisation {
  final double latitude;
  final double longitude;
  final double precision;
  final bool estReelle;

  ResultatLocalisation({
    required this.latitude,
    required this.longitude,
    required this.precision,
    required this.estReelle,
  });
}

class LocationService {
  static const double _latDefaut = 34.0209; // Rabat centre
  static const double _lngDefaut = -6.8343;

  static StreamSubscription<Position>? _streamPosition;
  static Function(ResultatLocalisation)? _onPositionUpdate;

  // ── Position actuelle ───────────────────────────────────────
  static Future<ResultatLocalisation> obtenirPosition() async {
    try {
      final serviceActif = await Geolocator.isLocationServiceEnabled();
      if (!serviceActif) return _positionDefaut();

      final permission = await _verifierPermissions();
      if (!permission) return _positionDefaut();

      // ✅ geolocator 12 : desiredAccuracy au lieu de locationSettings
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('GPS timeout'),
      );

      debugPrint('✅ GPS : ${position.latitude}, ${position.longitude}');
      return ResultatLocalisation(
        latitude: position.latitude,
        longitude: position.longitude,
        precision: position.accuracy,
        estReelle: true,
      );
    } catch (e) {
      debugPrint('❌ GPS fallback Rabat : $e');
      return _positionDefaut();
    }
  }

  // ── Suivi continu ───────────────────────────────────────────
  static void demarrerSuivi(Function(ResultatLocalisation) onUpdate) {
    _onPositionUpdate = onUpdate;
    _streamPosition?.cancel();

    // ✅ geolocator 12 : distanceFilter au lieu de LocationSettings
    _streamPosition = Geolocator.getPositionStream(
  locationSettings: const LocationSettings(
    accuracy: LocationAccuracy.medium,
    distanceFilter: 10,
  ),
).listen(
      (position) {
        _onPositionUpdate?.call(ResultatLocalisation(
          latitude: position.latitude,
          longitude: position.longitude,
          precision: position.accuracy,
          estReelle: true,
        ));
      },
      onError: (e) => debugPrint('❌ Stream GPS : $e'),
    );
  }

  // ── Arrêter le suivi ────────────────────────────────────────
  static void arreterSuivi() {
    _streamPosition?.cancel();
    _streamPosition = null;
  }

  // ── Distance en mètres ──────────────────────────────────────
  static double calculerDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }

  // ── Permissions ─────────────────────────────────────────────
  static Future<bool> _verifierPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  // ── Fallback Rabat ──────────────────────────────────────────
  static ResultatLocalisation _positionDefaut() {
    return ResultatLocalisation(
      latitude: _latDefaut,
      longitude: _lngDefaut,
      precision: 0,
      estReelle: false,
    );
  }
}
