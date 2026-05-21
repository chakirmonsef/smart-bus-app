// ============================================================
// screens/ecran_suivi.dart - Suivi en temps réel (corrigé)
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/app_state.dart';
import '../models/bus.dart';
import '../utils/theme.dart';
import '../widgets/widgets_communs.dart';
import '../utils/validators.dart';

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
              const Text(
                'Aucun bus suivi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Lancez une recherche et appuyez\nsur "Suivre ce bus"',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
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
              if (Navigator.canPop(context)) Navigator.pop(context);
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
                      horizontal: 12, vertical: 6),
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
                Expanded(
                  child: Text(
                    'Données mises à jour automatiquement',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const TitreSectionWidget(
                titre: '🗺️ Carte temps réel — OpenStreetMap'),
            const SizedBox(height: 12),

            // BUG FIX #1 & #3 : Utiliser des coords validées pour la carte.
            // Si busLatSuivi/busLngSuivi sont null ou hors zone → position initiale du bus.
            Builder(builder: (context) {
              final rawLat = etat.busLatSuivi ?? bus.latitude;
              final rawLng = etat.busLngSuivi ?? bus.longitude;
              final coords = GeoValidator.validerOuCorrect(rawLat, rawLng);
              return _CarteTrackingReelle(
                userLat: etat.latActuelle,
                userLng: etat.lngActuelle,
                busLat: coords.lat,
                busLng: coords.lng,
                bus: bus,
                gpsReel: etat.gpsReel,
              );
            }),

            const SizedBox(height: 20),

            // FIX: Utilise tempsRestant (minutes) pour l'affichage
            _CompteurArrivee(
              tempsRestantSecondes: etat.tempsRestantSecondes,
            ),

            const SizedBox(height: 20),

            const TitreSectionWidget(titre: '🚌 Informations'),
            const SizedBox(height: 12),
            // FIX: type explicite Bus au lieu de dynamic
            _InfosBus(bus: bus),

            const SizedBox(height: 20),

            const TitreSectionWidget(titre: '📍 Prochains arrêts'),
            const SizedBox(height: 12),
            _ProchainArrets(arrets: bus.arrets),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ─── Carte OpenStreetMap pour le suivi ────────────────────
class _CarteTrackingReelle extends StatefulWidget {
  final double userLat;
  final double userLng;
  final double busLat;
  final double busLng;
  final Bus bus;
  final bool gpsReel;

  const _CarteTrackingReelle({
    required this.userLat,
    required this.userLng,
    required this.busLat,
    required this.busLng,
    required this.bus,
    required this.gpsReel,
  });

  @override
  State<_CarteTrackingReelle> createState() => _CarteTrackingReelleState();
}

class _CarteTrackingReelleState extends State<_CarteTrackingReelle>
    with TickerProviderStateMixin {
  late MapController _mapController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  bool _centrerSurBus = true;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(_CarteTrackingReelle old) {
    super.didUpdateWidget(old);
    if (_centrerSurBus &&
        (old.busLat != widget.busLat || old.busLng != widget.busLng)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(LatLng(widget.busLat, widget.busLng), 15.0);
        }
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.gpsReel
                      ? AppColors.succes.withOpacity(0.15)
                      : AppColors.attention.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: widget.gpsReel
                        ? AppColors.succes
                        : AppColors.attention,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.gpsReel
                          ? Icons.gps_fixed
                          : Icons.gps_not_fixed,
                      size: 13,
                      color: widget.gpsReel
                          ? AppColors.succes
                          : AppColors.attention,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.gpsReel ? 'GPS réel' : 'Position simulée',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: widget.gpsReel
                            ? AppColors.succes
                            : AppColors.attention,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() => _centrerSurBus = true);
                  _mapController.move(
                      LatLng(widget.busLat, widget.busLng), 15.0);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.directions_bus,
                          size: 13, color: AppColors.accent),
                      SizedBox(width: 4),
                      Text('Bus',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.accent,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() => _centrerSurBus = false);
                  _mapController.move(
                      LatLng(widget.userLat, widget.userLng), 15.0);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaire.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.my_location,
                          size: 13, color: AppColors.primaire),
                      SizedBox(width: 4),
                      Text('Moi',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.primaire)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 280,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (context, _) {
                return FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(widget.busLat, widget.busLng),
                    initialZoom: 15.0,
                    minZoom: 10,
                    maxZoom: 19,
                    onMapEvent: (event) {
                      if (event.source == MapEventSource.dragStart) {
                        setState(() => _centrerSurBus = false);
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.smartbus.rabat',
                      maxZoom: 19,
                      fallbackUrl:
                          'https://a.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    ),
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [
                            LatLng(widget.userLat, widget.userLng),
                            LatLng(widget.busLat, widget.busLng),
                          ],
                          color: AppColors.accent.withOpacity(0.5),
                          strokeWidth: 2.5,
                          isDotted: true,
                        ),
                      ],
                    ),
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(widget.userLat, widget.userLng),
                          radius: 150,
                          color: AppColors.secondaire
                              .withOpacity(0.08 * _pulseAnim.value),
                          borderColor:
                              AppColors.secondaire.withOpacity(0.3),
                          borderStrokeWidth: 1,
                          useRadiusInMeter: true,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(widget.userLat, widget.userLng),
                          width: 54,
                          height: 54,
                          child: _MarqueurUtilisateurSuivi(
                            gpsReel: widget.gpsReel,
                            pulse: _pulseAnim.value,
                          ),
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(widget.busLat, widget.busLng),
                          width: 64,
                          height: 64,
                          child: _MarqueurBusLiveSuivi(
                            bus: widget.bus,
                            pulse: _pulseAnim.value,
                          ),
                        ),
                      ],
                    ),
                    const RichAttributionWidget(
                      popupInitialDisplayDuration: Duration(seconds: 3),
                      attributions: [
                        TextSourceAttribution('OpenStreetMap contributors'),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ElementLegende(
                couleur: AppColors.secondaire,
                icone: Icons.person_pin_circle,
                label: 'Ma position',
              ),
              const SizedBox(width: 20),
              _ElementLegende(
                couleur: AppColors.accent,
                icone: Icons.directions_bus,
                label: '${widget.bus.name} (LIVE)',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MarqueurUtilisateurSuivi extends StatelessWidget {
  final bool gpsReel;
  final double pulse;
  const _MarqueurUtilisateurSuivi(
      {required this.gpsReel, required this.pulse});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 54 * pulse,
          height: 54 * pulse,
          decoration: BoxDecoration(
            color: AppColors.secondaire.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.secondaire,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondaire.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            gpsReel ? Icons.person : Icons.location_on,
            color: Colors.white,
            size: 14,
          ),
        ),
      ],
    );
  }
}

class _MarqueurBusLiveSuivi extends StatelessWidget {
  final Bus bus;
  final double pulse;
  const _MarqueurBusLiveSuivi({required this.bus, required this.pulse});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 64 * pulse,
          height: 64 * pulse,
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.25),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_bus, color: Colors.white, size: 16),
              Text(
                bus.ligne,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: const Text(
              'LIVE',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 7,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class _ElementLegende extends StatelessWidget {
  final Color couleur;
  final IconData icone;
  final String label;
  const _ElementLegende(
      {required this.couleur, required this.icone, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, color: couleur, size: 16),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ─── Compteur d'arrivée ────────────────────────────────────
// FIX: Accepte les secondes et affiche minutes:secondes
class _CompteurArrivee extends StatelessWidget {
  final int tempsRestantSecondes;
  const _CompteurArrivee({required this.tempsRestantSecondes});

  @override
  Widget build(BuildContext context) {
    final minutes = tempsRestantSecondes ~/ 60;
    final secondes = tempsRestantSecondes % 60;

    Color couleur;
    String message;

    if (minutes <= 0 && secondes <= 0) {
      couleur = AppColors.danger;
      message = 'À l\'arrêt maintenant !';
    } else if (minutes <= 1) {
      couleur = AppColors.danger;
      message = 'Préparez-vous à monter !';
    } else if (minutes <= 3) {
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
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          // FIX: Affichage MM:SS précis
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                minutes > 0
                    ? '$minutes'
                    : secondes > 0
                        ? '< 1'
                        : '0',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'min',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),
                    if (minutes < 5)
                      Text(
                        '${secondes.toString().padLeft(2, '0')} sec',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14),
                      ),
                  ],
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
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ─── Informations détaillées du bus ───────────────────────
// FIX: Typage explicite Bus au lieu de dynamic
class _InfosBus extends StatelessWidget {
  final Bus bus;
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
              valeur:
                  '${bus.passagersActuels}/${bus.capaciteMax} (${bus.niveauConfort})',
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
          Flexible(
            child: Text(
              valeur,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14),
              textAlign: TextAlign.end,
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
                      estProchain
                          ? Icons.location_on
                          : Icons.radio_button_unchecked,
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
              if (i < arrets.take(5).length - 1)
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