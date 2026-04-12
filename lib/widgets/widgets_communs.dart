// ============================================================
// widgets/widgets_communs.dart - Composants UI réutilisables
// ============================================================

import 'package:flutter/material.dart';
import '../models/bus.dart';
import '../utils/theme.dart';

// ─── Carte de bus ───────────────────────────────────────────
/// Affiche les informations d'un bus dans une carte
class CarteBus extends StatelessWidget {
  final Bus bus;
  final bool estRecommande;
  final VoidCallback? onSuivre;

  const CarteBus({
    super.key,
    required this.bus,
    this.estRecommande = false,
    this.onSuivre,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: estRecommande
            ? const BorderSide(color: AppColors.accent, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête : Nom du bus + badge recommandé
            Row(
              children: [
                // Icône bus avec couleur de ligne
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaire,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      bus.ligne,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Nom et direction
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            bus.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (estRecommande) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '★ RECOMMANDÉ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        bus.direction,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // Temps d'arrivée
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${bus.tempsArrivee} min',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: bus.tempsArrivee <= 3
                            ? AppColors.danger
                            : AppColors.primaire,
                      ),
                    ),
                    Text(
                      bus.statut,
                      style: TextStyle(
                        fontSize: 11,
                        color: bus.statut == 'À l\'heure'
                            ? AppColors.succes
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Barre de remplissage
            _BarreRemplissage(bus: bus),

            const SizedBox(height: 12),

            // Bouton suivre
            if (onSuivre != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onSuivre,
                  icon: const Icon(Icons.gps_fixed, size: 18),
                  label: const Text('Suivre ce bus'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: estRecommande
                        ? AppColors.accent
                        : AppColors.primaire,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Barre de progression montrant le taux de remplissage
class _BarreRemplissage extends StatelessWidget {
  final Bus bus;

  const _BarreRemplissage({required this.bus});

  @override
  Widget build(BuildContext context) {
    final couleur = AppColors.remplissageColor(bus.tauxRemplissage);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.people, size: 16, color: couleur),
                const SizedBox(width: 4),
                Text(
                  '${bus.passagersActuels}/${bus.capaciteMax} passagers',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: couleur.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                bus.niveauConfort,
                style: TextStyle(
                  fontSize: 11,
                  color: couleur,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: bus.tauxRemplissage,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(couleur),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ─── En-tête de section ────────────────────────────────────
class TitreSectionWidget extends StatelessWidget {
  final String titre;
  final String? sousTitre;
  final Widget? action;

  const TitreSectionWidget({
    super.key,
    required this.titre,
    this.sousTitre,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titre,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaire,
              ),
            ),
            if (sousTitre != null)
              Text(
                sousTitre!,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
        if (action != null) action!,
      ],
    );
  }
}

// ─── Badge de statut ───────────────────────────────────────
class BadgeStatut extends StatelessWidget {
  final String texte;
  final Color couleur;
  final IconData icone;

  const BadgeStatut({
    super.key,
    required this.texte,
    required this.couleur,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: couleur.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 14, color: couleur),
          const SizedBox(width: 4),
          Text(
            texte,
            style: TextStyle(
              fontSize: 12,
              color: couleur,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Indicateur de chargement ──────────────────────────────
class ChargementWidget extends StatelessWidget {
  final String message;

  const ChargementWidget({
    super.key,
    this.message = 'Chargement...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primaire),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}