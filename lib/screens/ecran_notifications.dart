// ============================================================
// screens/ecran_notifications.dart - Centre de notifications
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';

class EcranNotifications extends StatelessWidget {
  const EcranNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (etat.notifications.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.clear_all, color: Colors.white),
              label: const Text(
                'Tout effacer',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: etat.effacerNotifications,
            ),
        ],
      ),
      body: etat.notifications.isEmpty
          ? _EtatVide()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: etat.notifications.length,
              itemBuilder: (ctx, i) {
                final notif = etat.notifications[i];
                return _CarteNotification(
                  titre: notif['titre'] ?? '',
                  message: notif['message'] ?? '',
                  heure: notif['heure'] ?? '',
                  estRecente: i == 0,
                );
              },
            ),
      // Bouton de test pour déclencher une notification
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _testerNotification(context),
        backgroundColor: AppColors.primaire,
        icon: const Icon(Icons.notifications_active, color: Colors.white),
        label: const Text(
          'Simuler une notif',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  void _testerNotification(BuildContext context) {
    final etat = context.read<AppState>();
    etat.ajouterNotification(
      '🚌 Votre bus arrive dans 2 minutes',
      'Bus 4 — Direction Ain Diab est presque à votre arrêt !',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification simulée !'),
        backgroundColor: AppColors.succes,
        duration: Duration(seconds: 2),
      ),
    );
  }
}

// ─── État vide ─────────────────────────────────────────────
class _EtatVide extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primaire.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none,
              size: 50,
              color: AppColors.primaire,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune notification',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaire,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Suivez un bus pour recevoir\ndes alertes en temps réel',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.symmetric(horizontal: 32),
            decoration: BoxDecoration(
              color: AppColors.primaire.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaire.withOpacity(0.1),
              ),
            ),
            child: Column(
              children: [
                const Icon(Icons.tips_and_updates,
                    color: AppColors.secondaire, size: 24),
                const SizedBox(height: 8),
                Text(
                  'Conseil : Appuyez sur "Suivre ce bus" depuis\nles résultats de recherche pour\nactiver les notifications.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Carte de notification ─────────────────────────────────
class _CarteNotification extends StatelessWidget {
  final String titre;
  final String message;
  final String heure;
  final bool estRecente;

  const _CarteNotification({
    required this.titre,
    required this.message,
    required this.heure,
    this.estRecente = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: estRecente
            ? AppColors.primaire.withOpacity(0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: estRecente
              ? AppColors.secondaire.withOpacity(0.3)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaire.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.notifications_active,
            color: AppColors.primaire,
            size: 22,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                titre,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: estRecente ? AppColors.primaire : Colors.black87,
                ),
              ),
            ),
            Text(
              heure,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            message,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}