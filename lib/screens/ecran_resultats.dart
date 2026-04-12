// ============================================================
// screens/ecran_resultats.dart - Analyse et recommandation
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/bus.dart';
import '../models/trajet.dart';
import '../utils/theme.dart';
import '../widgets/widgets_communs.dart';
import 'ecran_suivi.dart';

class EcranResultats extends StatelessWidget {
  const EcranResultats({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();
    final trajet = etat.trajetActuel;

    if (etat.chargement) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analyse en cours...')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primaire),
              SizedBox(height: 20),
              Text(
                '🤖 Analyse intelligente en cours...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Comparaison des bus disponibles'),
            ],
          ),
        ),
      );
    }

    if (trajet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Résultats')),
        body: const Center(
          child: Text('Aucun trajet trouvé. Veuillez réessayer.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Meilleur trajet trouvé'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => etat.rechercherTrajet(
              trajet.depart,
              trajet.destination,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Résumé du trajet ────────────────────────────
            _CarteResume(trajet: trajet),

            const SizedBox(height: 20),

            // ── Recommandation IA ───────────────────────────
            _CarteRecommandation(trajet: trajet),

            const SizedBox(height: 20),

            // ── Comparaison des bus ─────────────────────────
            const TitreSectionWidget(
              titre: '📊 Comparaison des bus',
              sousTitre: 'Analyse temps / confort',
            ),
            const SizedBox(height: 12),
            ...etat.comparaisons.map(
              (c) => _CarteComparaison(comparaison: c),
            ),

            const SizedBox(height: 20),

            // ── Bus recommandé en détail ────────────────────
            const TitreSectionWidget(
              titre: '🚌 Bus recommandé',
            ),
            const SizedBox(height: 12),
            CarteBus(
              bus: trajet.busRecommande,
              estRecommande: true,
              onSuivre: () => _suivreBus(context, trajet.busRecommande),
            ),

            // Bus alternatif si disponible
            if (trajet.busAlternatif != null) ...[
              const TitreSectionWidget(titre: '🔄 Alternative'),
              const SizedBox(height: 12),
              CarteBus(
                bus: trajet.busAlternatif!,
                onSuivre: () => _suivreBus(context, trajet.busAlternatif!),
              ),
            ],

            const SizedBox(height: 20),

            // ── Arrêts du trajet ────────────────────────────
            _ListeArrets(bus: trajet.busRecommande),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _suivreBus(BuildContext context, Bus bus) {
    context.read<AppState>().commencerSuivi(bus);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EcranSuivi()),
    );
  }
}

// ─── Carte résumé du trajet ────────────────────────────────
class _CarteResume extends StatelessWidget {
  final Trajet trajet;

  const _CarteResume({required this.trajet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaire, AppColors.secondaire],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Votre trajet',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),

          // Départ → Destination
          Row(
            children: [
              const Icon(Icons.my_location, color: AppColors.accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trajet.depart,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 9),
            child: Container(
              width: 2,
              height: 16,
              color: Colors.white30,
            ),
          ),
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.danger, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trajet.destination,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Statistiques
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Stat(
                valeur: '${trajet.busRecommande.tempsArrivee} min',
                label: 'Attente',
                icone: Icons.schedule,
              ),
              _Stat(
                valeur: '${trajet.tempsTotal} min',
                label: 'Total',
                icone: Icons.timer,
              ),
              _Stat(
                valeur: '${trajet.stationDepart.distanceFormatee}',
                label: 'Station',
                icone: Icons.directions_walk,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String valeur;
  final String label;
  final IconData icone;

  const _Stat({
    required this.valeur,
    required this.label,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icone, color: AppColors.accent, size: 20),
        const SizedBox(height: 4),
        Text(
          valeur,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }
}

// ─── Carte de recommandation IA ────────────────────────────
class _CarteRecommandation extends StatelessWidget {
  final Trajet trajet;

  const _CarteRecommandation({required this.trajet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🤖 Recommandation SmartBus',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.primaire,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  trajet.raison,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade800,
                    height: 1.4,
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

// ─── Carte de comparaison ──────────────────────────────────
class _CarteComparaison extends StatelessWidget {
  final ComparaisonBus comparaison;

  const _CarteComparaison({required this.comparaison});

  @override
  Widget build(BuildContext context) {
    final estPremier = comparaison.rang == 1;
    final couleur = estPremier ? AppColors.succes : AppColors.secondaire;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: estPremier
            ? const BorderSide(color: AppColors.succes, width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Rang
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: couleur,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '#${comparaison.rang}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info bus
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${comparaison.bus.name} — ${comparaison.bus.tempsArrivee} min',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        comparaison.avantage,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      if (comparaison.inconvenient != '—') ...[
                        const SizedBox(width: 8),
                        Text(
                          comparaison.inconvenient,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Score visuel
            Column(
              children: [
                Text(
                  '${(comparaison.bus.tauxRemplissage * 100).round()}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.remplissageColor(
                      comparaison.bus.tauxRemplissage,
                    ),
                  ),
                ),
                const Text(
                  'rempli',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Liste des arrêts ──────────────────────────────────────
class _ListeArrets extends StatelessWidget {
  final Bus bus;

  const _ListeArrets({required this.bus});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitreSectionWidget(
          titre: 'Arrêts du ${bus.name}',
          sousTitre: '${bus.arrets.length} arrêts',
        ),
        const SizedBox(height: 12),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: bus.arrets.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: Colors.grey.shade200,
            ),
            itemBuilder: (ctx, i) {
              final estPremier = i == 0;
              final estDernier = i == bus.arrets.length - 1;

              return ListTile(
                dense: true,
                leading: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: estPremier
                        ? AppColors.accent
                        : estDernier
                            ? AppColors.danger
                            : AppColors.primaire.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: estPremier || estDernier
                            ? Colors.white
                            : AppColors.primaire,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  bus.arrets[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: estPremier || estDernier
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                trailing: estPremier
                    ? const BadgeStatut(
                        texte: 'Départ',
                        couleur: AppColors.accent,
                        icone: Icons.my_location,
                      )
                    : estDernier
                        ? const BadgeStatut(
                            texte: 'Terminus',
                            couleur: AppColors.danger,
                            icone: Icons.flag,
                          )
                        : null,
              );
            },
          ),
        ),
      ],
    );
  }
}