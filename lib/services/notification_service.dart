// ============================================================
// services/notification_service.dart - Notifications simulées
// ============================================================

import 'dart:async';
import '../models/bus.dart';

/// Callback appelé quand une notification doit être affichée
typedef NotificationCallback = void Function(String titre, String message);

/// Service de notifications pour les alertes bus
/// (Simulé - pas de vraies push notifications)
class NotificationService {
  static NotificationCallback? _callback;
  static Timer? _timer;
  static Bus? _busActif;

  /// Enregistre le callback pour afficher les notifications
  static void setCallback(NotificationCallback callback) {
    _callback = callback;
  }

  /// Commence à surveiller l'arrivée d'un bus
  static void surveillerBus(Bus bus) {
    _busActif = bus;
    _annulerSurveillance(); // Annule l'ancienne surveillance

    // Simule des notifications selon le temps restant
    _programmerNotifications(bus.tempsArrivee);
  }

  /// Programme les notifications à des intervalles simulés
  static void _programmerNotifications(int tempsInitial) {
    int tempsRestant = tempsInitial;

    // Notification immédiate si le bus arrive dans 2 min ou moins
    if (tempsRestant <= 2) {
      _envoyerNotification(
        '🚌 Bus imminent !',
        '${_busActif?.name} arrive dans $tempsRestant minute(s) !',
      );
    }

    // Vérifie toutes les 30 secondes (simulé comme 1 minute)
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      tempsRestant--;

      if (tempsRestant == 3) {
        _envoyerNotification(
          '🚌 Bus dans 3 minutes',
          'Préparez-vous ! ${_busActif?.name} arrive bientôt.',
        );
      } else if (tempsRestant == 1) {
        _envoyerNotification(
          '⚡ Bus dans 1 minute !',
          '${_busActif?.name} est presque à votre arrêt !',
        );
      } else if (tempsRestant == 0) {
        _envoyerNotification(
          '🎯 Bus à l\'arrêt !',
          '${_busActif?.name} est maintenant à votre arrêt.',
        );
        timer.cancel();
      } else if (tempsRestant < 0) {
        timer.cancel();
      }
    });
  }

  static void _envoyerNotification(String titre, String message) {
    _callback?.call(titre, message);
  }

  /// Annule la surveillance en cours
  static void _annulerSurveillance() {
    _timer?.cancel();
    _timer = null;
  }

  /// Arrête toutes les notifications
  static void arreter() {
    _annulerSurveillance();
    _busActif = null;
  }
}