// ============================================================
// screens/ecran_suivi.dart - Suivi en temps réel du bus
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';
import '../widgets/carte_simulee.dart';
import '../widgets/widgets_communs.dart';

class EcranSuivi extends StatelessWidget {
  const EcranSuivi({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();
    final bus = etat.busSuivi;

    if (bus == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Suivi temps réel')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_bus_filled,
                  size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Aucun bus suivi'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: Text('Suivi — ${bus.name}'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.stop_circle, color: AppColors.danger),
            label: const Text(
              'Arrêter',
              style: TextStyle(color: AppColors.danger),
            ),
            onPressed: () {
              etat.arreterSuivi();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Badge LIVE ─────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, color: Colors.white, size: 8),
                      SizedBox(width: 6),
                      Text(
                        'EN DIRECT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Données mises à jour automatiquement',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Carte GPS ──────────────────────────────────
            const TitreSectionWidget(titre: '📍 Position GPS'),
            const SizedBox(height: 12),

            CarteSimulee(
              latCentre: etat.latActuelle,
              lngCentre: etat.lngActuelle,
              stations: [],
              bus: [],
              busLat: etat.busLatSuivi ?? bus.latitude,
              busLng: etat.busLngSuivi ?? bus.longitude,
            ),

            const SizedBox(height: 20),

            // ── Compte à rebours ───────────────────────────
            _CompteurArrivee(tempsRestant: etat.tempsRestant),

            const SizedBox(height: 20),

            // ── Informations du bus ────────────────────────
            const TitreSectionWidget(titre: '🚌 Informations'),
            const SizedBox(height: 12),
            _InfosBus(bus: bus),

            const SizedBox(height: 20),

            // ── Arrêts ─────────────────────────────────────
            const TitreSectionWidget(
              titre: '📍 Prochains arrêts',
            ),
            const SizedBox(height: 12),
            _ProchainArrets(arrets: bus.arrets),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ─── Compteur d'arrivée ────────────────────────────────────
class _CompteurArrivee extends StatelessWidget {
  final int tempsRestant;

  const _CompteurArrivee({required this.tempsRestant});

  @override
  Widget build(BuildContext context) {
    Color couleur;
    String message;

    if (tempsRestant <= 1) {
      couleur = AppColors.danger;
      message = 'À l\'arrêt maintenant !';
    } else if (tempsRestant <= 3) {
      couleur = AppColors.attention;
      message = 'Préparez-vous à monter !';
    } else {
      couleur = AppColors.primaire;
      message = 'Restez à l\'arrêt';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [couleur, couleur.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: couleur.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Votre bus arrive dans',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$tempsRestant',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 12, left: 4),
                child: Text(
                  'min',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Informations détaillées du bus ───────────────────────
class _InfosBus extends StatelessWidget {
  final bus;

  const _InfosBus({required this.bus});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _LignInfo(
              label: 'Ligne',
              valeur: bus.name,
              icone: Icons.directions_bus,
              couleur: AppColors.primaire,
            ),
            const Divider(),
            _LignInfo(
              label: 'Direction',
              valeur: bus.direction,
              icone: Icons.navigation,
              couleur: AppColors.secondaire,
            ),
            const Divider(),
            _LignInfo(
              label: 'Statut',
              valeur: bus.statut,
              icone: Icons.info_outline,
              couleur: bus.statut == 'À l\'heure'
                  ? AppColors.succes
                  : AppColors.danger,
            ),
            const Divider(),
            _LignInfo(
              label: 'Passagers',
              valeur: '${bus.passagersActuels}/${bus.capaciteMax} (${bus.niveauConfort})',
              icone: Icons.people,
              couleur: AppColors.remplissageColor(bus.tauxRemplissage),
            ),
          ],
        ),
      ),
    );
  }
}

class _LignInfo extends StatelessWidget {
  final String label;
  final String valeur;
  final IconData icone;
  final Color couleur;

  const _LignInfo({
    required this.label,
    required this.valeur,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icone, color: couleur, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const Spacer(),
          Text(
            valeur,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Prochains arrêts ──────────────────────────────────────
class _ProchainArrets extends StatelessWidget {
  final List<String> arrets;

  const _ProchainArrets({required this.arrets});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: arrets.take(5).toList().asMap().entries.map((entry) {
          final i = entry.key;
          final arret = entry.value;
          final estProchain = i == 0;

          return Column(
            children: [
              ListTile(
                leading: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: estProchain
                            ? AppColors.accent
                            : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Icon(
                      estProchain ? Icons.location_on : Icons.radio_button_unchecked,
                      color: estProchain ? Colors.white : Colors.grey,
                      size: 18,
                    ),
                  ],
                ),
                title: Text(
                  arret,
                  style: TextStyle(
                    fontWeight: estProchain
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: estProchain
                        ? AppColors.primaire
                        : Colors.grey.shade700,
                  ),
                ),
                trailing: estProchain
                    ? const BadgeStatut(
                        texte: 'Suivant',
                        couleur: AppColors.accent,
                        icone: Icons.navigate_next,
                      )
                    : null,
              ),
              if (i < arrets.length - 1)
                Padding(
                  padding: const EdgeInsets.only(left: 28),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 2,
                      height: 10,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}