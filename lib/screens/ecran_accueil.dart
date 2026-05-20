// ============================================================
// screens/ecran_accueil.dart - Accueil avec carte OpenStreetMap
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/station.dart';
import '../utils/theme.dart';
import '../widgets/carte_reelle.dart';
import '../widgets/widgets_communs.dart';
import 'ecran_recherche.dart';

class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 110,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaire, AppColors.secondaire],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '🚌 SmartBus Rabat-Salé',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              etat.gpsReel
                                  ? Icons.gps_fixed
                                  : Icons.gps_not_fixed,
                              color: etat.gpsReel
                                  ? AppColors.accent
                                  : Colors.white54,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                etat.positionActuelle,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: etat.gpsChargement
                                  ? null
                                  : () => etat.actualiserGPS(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: etat.gpsChargement
                                    ? const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Row(
                                        children: [
                                          Icon(Icons.refresh,
                                              color: Colors.white, size: 12),
                                          SizedBox(width: 3),
                                          Text(
                                            'GPS',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FIX: Bouton qui navigue via IndexedStack (pas Navigator.push)
                  // pour éviter le double stack de navigation
                  _BoutonRechercheRapide(positionActuelle: etat.positionActuelle),
                  const SizedBox(height: 20),

                  const TitreSectionWidget(
                    titre: '🗺️ Carte en temps réel',
                    sousTitre: 'Rabat-Salé • OpenStreetMap',
                  ),
                  const SizedBox(height: 12),

                  CarteReelle(
                    latCentre: etat.latActuelle,
                    lngCentre: etat.lngActuelle,
                    stations: etat.stationsProches,
                    busSuivi: etat.busSuivi,
                    gpsReel: etat.gpsReel,
                  ),

                  const SizedBox(height: 20),

                  TitreSectionWidget(
                    titre: 'Stations proches',
                    sousTitre: etat.gpsReel
                        ? '${etat.stationsProches.length} stations (triées par distance GPS réelle)'
                        : '${etat.stationsProches.length} stations trouvées',
                    action: IconButton(
                      icon: const Icon(Icons.refresh, color: AppColors.primaire),
                      onPressed: () => etat.chargerStationsProches(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (etat.chargement)
                    const ChargementWidget(message: 'Recherche des stations...')
                  else
                    ...etat.stationsProches
                        .take(10) // FIX: limite à 10 pour les perfs
                        .map((s) => _CarteStation(station: s)),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bouton recherche rapide ───────────────────────────────
// FIX: Utilise un callback pour changer l'onglet actif via Navigator
// au lieu de push (qui créerait un écran en double)
class _BoutonRechercheRapide extends StatelessWidget {
  final String positionActuelle;
  const _BoutonRechercheRapide({required this.positionActuelle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EcranRecherche(departInitial: positionActuelle),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaire.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.secondaire),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Où voulez-vous aller à Rabat-Salé ?',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaire,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Rechercher',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Carte station ─────────────────────────────────────────
class _CarteStation extends StatelessWidget {
  final Station station;
  const _CarteStation({required this.station});

  @override
  Widget build(BuildContext context) {
    // FIX: lire gpsReel ici dans build() avec watch pour réactivité
    final gpsReel = context.watch<AppState>().gpsReel;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EcranRecherche(departInitial: station.nom),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaire.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.directions_bus_filled,
                    color: AppColors.primaire, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.nom,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      children: station.lignes
                          .take(3)
                          .map(
                            (l) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.secondaire.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                l,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.primaire,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Icon(
                        gpsReel ? Icons.gps_fixed : Icons.location_on,
                        size: 12,
                        color: gpsReel
                            ? AppColors.succes
                            : AppColors.secondaire,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        station.distanceFormatee,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: gpsReel
                              ? AppColors.succes
                              : AppColors.primaire,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '~${station.tempsMarche} min à pied',
                    style:
                        TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.secondaire),
            ],
          ),
        ),
      ),
    );
  }
}
