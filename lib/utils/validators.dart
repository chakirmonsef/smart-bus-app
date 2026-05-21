// ============================================================
// utils/validators.dart - Validation GPS et filtrage de ligne
// ============================================================

/// Bounds géographiques autorisées : Grand Rabat-Salé
/// lat: 33.88 → 34.12  |  lng: -7.00 → -6.72
class GeoValidator {
  static const double _latMin = 33.88;
  static const double _latMax = 34.12;
  static const double _lngMin = -7.00;
  static const double _lngMax = -6.72;

  /// Retourne true si la position est dans la zone autorisée
  static bool estValide(double lat, double lng) {
    if (lat.isNaN || lng.isNaN || lat.isInfinite || lng.isInfinite) {
      return false;
    }
    return lat >= _latMin && lat <= _latMax && lng >= _lngMin && lng <= _lngMax;
  }

  /// Clamp : ramène une coordonnée dans les bornes si hors-zone
  static double clampLat(double lat) => lat.clamp(_latMin, _latMax);
  static double clampLng(double lng) => lng.clamp(_lngMin, _lngMax);

  /// Valide ET corrige : retourne une position garantie dans la zone.
  /// Si la position est invalide (NaN / infini), retourne le centre de Rabat.
  static ({double lat, double lng}) validerOuCorrect(double lat, double lng) {
    if (lat.isNaN || lng.isNaN || lat.isInfinite || lng.isInfinite) {
      return (lat: 34.0209, lng: -6.8343); // Rabat centre
    }
    return (lat: clampLat(lat), lng: clampLng(lng));
  }
}

/// Vérifie qu'un bus appartient bien à une ligne active
class LigneValidator {
  /// Normalise un code de ligne pour la comparaison
  /// Ex: "Bus 9" → "9", "L9" → "9", "bus9" → "9"
  static String normaliser(String ligne) {
    return ligne
        .replaceAll(RegExp(r'[^0-9a-zA-Z]'), '')
        .replaceAll(RegExp(r'^[Bb]us', caseSensitive: false), '')
        .replaceAll(RegExp(r'^[Ll]', caseSensitive: false), '')
        .trim()
        .toLowerCase();
  }

  /// Retourne true si [busLigne] correspond à [ligneActive]
  /// Gère les formats mixtes : "Bus 9" == "L9" == "9"
  static bool appartientALigne(String busLigne, String ligneActive) {
    if (busLigne.isEmpty || ligneActive.isEmpty) return false;
    // Comparaison directe d'abord
    if (busLigne == ligneActive) return true;
    // Comparaison normalisée
    return normaliser(busLigne) == normaliser(ligneActive);
  }
}
