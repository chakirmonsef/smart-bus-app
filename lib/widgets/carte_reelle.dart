// ============================================================
// widgets/carte_reelle.dart - Vraie carte OpenStreetMap + GPS
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import '../models/bus.dart';
import '../models/station.dart';
import '../utils/theme.dart';
import '../utils/validators.dart';

class CarteReelle extends StatefulWidget {
  final double latCentre;
  final double lngCentre;
  final List<Station> stations;
  final Bus? busSuivi;
  final bool gpsReel; // affiche badge "GPS réel" ou "Position simulée"

  const CarteReelle({
    super.key,
    required this.latCentre,
    required this.lngCentre,
    required this.stations,
    this.busSuivi,
    this.gpsReel = false,
  });

  @override
  State<CarteReelle> createState() => _CarteReelleState();
}

class _CarteReelleState extends State<CarteReelle> {
  late MapController _mapController;
  Station? _stationSelectionnee;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didUpdateWidget(CarteReelle old) {
    super.didUpdateWidget(old);
    // Recentre la carte si la position change
    if (old.latCentre != widget.latCentre ||
        old.lngCentre != widget.lngCentre) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(
          LatLng(widget.latCentre, widget.lngCentre),
          14.5,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Badge GPS ──────────────────────────────────────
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
                    color:
                        widget.gpsReel ? AppColors.succes : AppColors.attention,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.gpsReel ? Icons.gps_fixed : Icons.gps_not_fixed,
                      size: 14,
                      color: widget.gpsReel
                          ? AppColors.succes
                          : AppColors.attention,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.gpsReel
                          ? 'GPS réel actif'
                          : 'Position par défaut (Rabat)',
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
              // Bouton recentrer
              GestureDetector(
                onTap: () => _mapController.move(
                  LatLng(widget.latCentre, widget.lngCentre),
                  14.5,
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaire.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.my_location,
                          size: 14, color: AppColors.primaire),
                      SizedBox(width: 4),
                      Text('Recentrer',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.primaire)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Carte OpenStreetMap ────────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 250,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(widget.latCentre, widget.lngCentre),
                initialZoom: 14.5,
                minZoom: 10,
                maxZoom: 19,
                onTap: (_, __) => setState(() => _stationSelectionnee = null),
              ),
              children: [
                // ── Tuiles OpenStreetMap (100% gratuit) ─────
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.smartbus.rabat',
                  maxZoom: 19,
                  fallbackUrl:
                      'https://a.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  // Annule les requêtes de tuiles hors-écran → meilleure perf web
                  tileProvider: CancellableNetworkTileProvider(),
                ),

                // ── Cercle de rayon autour de l'utilisateur ─
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(widget.latCentre, widget.lngCentre),
                      radius: 300, // 300 mètres
                      color: AppColors.secondaire.withOpacity(0.08),
                      borderColor: AppColors.secondaire.withOpacity(0.3),
                      borderStrokeWidth: 1,
                      useRadiusInMeter: true,
                    ),
                  ],
                ),

                // ── Marqueurs des stations ───────────────────
                MarkerLayer(
                  markers: widget.stations
                      // BUG FIX #1 : ignorer les stations hors zone
                      .where((s) =>
                          GeoValidator.estValide(s.latitude, s.longitude))
                      .map((s) => Marker(
                            point: LatLng(s.latitude, s.longitude),
                            width: 44,
                            height: 44,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _stationSelectionnee = s),
                              child: _MarqueurStation(
                                station: s,
                                estSelectionnee:
                                    _stationSelectionnee?.id == s.id,
                              ),
                            ),
                          ))
                      .toList(),
                ),

                // ── Bus suivi (position LIVE) ────────────────
                // BUG FIX #1 : Vérifier que les coords du bus sont valides
                // avant de placer le marqueur (évite mer / positions impossibles)
                if (widget.busSuivi != null &&
                    GeoValidator.estValide(
                      widget.busSuivi!.latitude,
                      widget.busSuivi!.longitude,
                    ))
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          widget.busSuivi!.latitude,
                          widget.busSuivi!.longitude,
                        ),
                        width: 54,
                        height: 54,
                        child: _MarqueurBusLive(bus: widget.busSuivi!),
                      ),
                    ],
                  ),

                // ── Position GPS de l'utilisateur ───────────
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(widget.latCentre, widget.lngCentre),
                      width: 54,
                      height: 54,
                      child: _MarqueurUtilisateur(gpsReel: widget.gpsReel),
                    ),
                  ],
                ),

                // ── Attribution OpenStreetMap (obligatoire) ──
                const RichAttributionWidget(
                  popupInitialDisplayDuration: Duration(seconds: 3),
                  attributions: [
                    TextSourceAttribution(
                      'OpenStreetMap contributors',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ── Info bulle station sélectionnée ───────────────
        if (_stationSelectionnee != null)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondaire.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaire.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaire,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.directions_bus,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _stationSelectionnee!.nom,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.primaire,
                        ),
                      ),
                      Text(
                        '${_stationSelectionnee!.lignes.join(", ")} · ${_stationSelectionnee!.distanceFormatee}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _stationSelectionnee = null),
                  color: Colors.grey,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ─── Marqueur position utilisateur ────────────────────────
class _MarqueurUtilisateur extends StatelessWidget {
  final bool gpsReel;
  const _MarqueurUtilisateur({required this.gpsReel});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo externe
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.secondaire.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
        ),
        // Point central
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

// ─── Marqueur station de bus ───────────────────────────────
class _MarqueurStation extends StatelessWidget {
  final Station station;
  final bool estSelectionnee;

  const _MarqueurStation({
    required this.station,
    this.estSelectionnee = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: estSelectionnee ? AppColors.accent : AppColors.primaire,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(estSelectionnee ? 0.3 : 0.15),
            blurRadius: estSelectionnee ? 8 : 4,
            spreadRadius: estSelectionnee ? 2 : 0,
          ),
        ],
      ),
      child: const Icon(Icons.directions_bus_filled,
          color: Colors.white, size: 22),
    );
  }
}

// ─── Marqueur bus suivi LIVE ───────────────────────────────
class _MarqueurBusLive extends StatelessWidget {
  final Bus bus;
  const _MarqueurBusLive({required this.bus});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Halo vert
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
        ),
        // Bus
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_bus, color: Colors.white, size: 14),
              Text(
                bus.ligne,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // Badge LIVE
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(6),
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
