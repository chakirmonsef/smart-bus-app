// ============================================================
// widgets/carte_simulee.dart - Carte simulée avec Canvas
// ============================================================

import 'package:flutter/material.dart';
import 'dart:math';
import '../utils/theme.dart';

/// Données d'un élément à afficher sur la carte
class ElementCarte {
  final double lat;
  final double lng;
  final String label;
  final Color couleur;
  final IconData icone;

  ElementCarte({
    required this.lat,
    required this.lng,
    required this.label,
    required this.couleur,
    required this.icone,
  });
}

/// Widget qui dessine une carte simulée avec CustomPainter
class CarteSimulee extends StatefulWidget {
  final double latCentre;
  final double lngCentre;
  final List<ElementCarte> stations;
  final List<ElementCarte> bus;
  final double? busLat;
  final double? busLng;

  const CarteSimulee({
    super.key,
    required this.latCentre,
    required this.lngCentre,
    required this.stations,
    required this.bus,
    this.busLat,
    this.busLng,
  });

  @override
  State<CarteSimulee> createState() => _CarteSimuleeState();
}

class _CarteSimuleeState extends State<CarteSimulee>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Animation pulsante pour les bus
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _CartePainter(
              latCentre: widget.latCentre,
              lngCentre: widget.lngCentre,
              stations: widget.stations,
              bus: widget.bus,
              pulseScale: _pulseAnimation.value,
              busLat: widget.busLat,
              busLng: widget.busLng,
            ),
            child: const SizedBox(
              width: double.infinity,
              height: 220,
            ),
          );
        },
      ),
    );
  }
}

/// Painter qui dessine tous les éléments de la carte
class _CartePainter extends CustomPainter {
  final double latCentre;
  final double lngCentre;
  final List<ElementCarte> stations;
  final List<ElementCarte> bus;
  final double pulseScale;
  final double? busLat;
  final double? busLng;

  static const double _echelle = 50000.0; // pixels par degré

  _CartePainter({
    required this.latCentre,
    required this.lngCentre,
    required this.stations,
    required this.bus,
    required this.pulseScale,
    this.busLat,
    this.busLng,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);

    // ── Fond de la carte ────────────────────────────────────
    final fondPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFE8F4F8),
          const Color(0xFFD4EAF5),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), fondPaint);

    // ── Quadrillage (rues simulées) ──────────────────────────
    _dessinerRues(canvas, size);

    // ── Convertit lat/lng en pixels ─────────────────────────
    Offset positionDepuis(double lat, double lng) {
      final dx = (lng - lngCentre) * _echelle;
      final dy = -(lat - latCentre) * _echelle;
      return Offset(centre.dx + dx, centre.dy + dy);
    }

    // ── Stations ────────────────────────────────────────────
    for (final station in stations) {
      final pos = positionDepuis(station.lat, station.lng);
      _dessinerStation(canvas, pos, station.label, station.couleur);
    }

    // ── Bus en mouvement ────────────────────────────────────
    for (final b in bus) {
      final pos = positionDepuis(b.lat, b.lng);
      _dessinerBus(canvas, pos, b.label, b.couleur, pulseScale);
    }

    // ── Position de l'utilisateur ───────────────────────────
    _dessinerUtilisateur(canvas, centre, pulseScale);

    // ── Bus suivi (position GPS mise à jour) ─────────────────
    if (busLat != null && busLng != null) {
      final pos = positionDepuis(busLat!, busLng!);
      _dessinerBusSuivi(canvas, pos, pulseScale);
    }
  }

  void _dessinerRues(Canvas canvas, Size size) {
    final paintRue = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Rues horizontales
    for (int i = 1; i < 5; i++) {
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintRue);
    }

    // Rues verticales
    for (int i = 1; i < 6; i++) {
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paintRue);
    }
  }

  void _dessinerStation(Canvas canvas, Offset pos, String label, Color couleur) {
    if (pos.dx < 0 || pos.dx > 500 || pos.dy < 0 || pos.dy > 300) return;

    // Cercle de la station
    canvas.drawCircle(pos, 10, Paint()..color = couleur);
    canvas.drawCircle(
      pos, 10,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Icône arrêt de bus
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '🚏',
        style: TextStyle(fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(pos.dx - 6, pos.dy - 6));

    // Label
    final labelPainter = TextPainter(
      text: TextSpan(
        text: label.length > 12 ? '${label.substring(0, 12)}...' : label,
        style: const TextStyle(
          color: AppColors.primaire,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelPainter.paint(canvas, Offset(pos.dx - 20, pos.dy + 13));
  }

  void _dessinerBus(Canvas canvas, Offset pos, String label, Color couleur, double pulse) {
    if (pos.dx < 0 || pos.dx > 500 || pos.dy < 0 || pos.dy > 300) return;

    // Halo pulsant
    canvas.drawCircle(
      pos,
      16 * pulse,
      Paint()..color = couleur.withOpacity(0.2),
    );

    // Corps du bus
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: 24, height: 16),
        const Radius.circular(4),
      ),
      Paint()..color = couleur,
    );

    // Numéro de ligne
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(pos.dx - textPainter.width / 2, pos.dy - 5));
  }

  void _dessinerUtilisateur(Canvas canvas, Offset pos, double pulse) {
    // Halo pulsant bleu
    canvas.drawCircle(
      pos,
      20 * pulse,
      Paint()..color = AppColors.secondaire.withOpacity(0.2),
    );

    // Cercle extérieur
    canvas.drawCircle(pos, 14, Paint()..color = Colors.white);

    // Point bleu central
    canvas.drawCircle(pos, 10, Paint()..color = AppColors.secondaire);

    // Flèche de direction (triangle)
    final chemin = Path()
      ..moveTo(pos.dx, pos.dy - 14)
      ..lineTo(pos.dx - 6, pos.dy - 6)
      ..lineTo(pos.dx + 6, pos.dy - 6)
      ..close();
    canvas.drawPath(chemin, Paint()..color = AppColors.secondaire);

    // Label "Moi"
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Moi',
        style: TextStyle(
          color: AppColors.primaire,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(pos.dx - 8, pos.dy + 16));
  }

  void _dessinerBusSuivi(Canvas canvas, Offset pos, double pulse) {
    if (pos.dx < 0 || pos.dx > 500 || pos.dy < 0 || pos.dy > 300) return;

    // Halo vert pulsant
    canvas.drawCircle(
      pos,
      20 * pulse,
      Paint()..color = AppColors.accent.withOpacity(0.3),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos, width: 28, height: 18),
        const Radius.circular(5),
      ),
      Paint()..color = AppColors.accent,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'LIVE',
        style: TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(pos.dx - textPainter.width / 2, pos.dy - 5));
  }

  @override
  bool shouldRepaint(covariant _CartePainter old) =>
      old.pulseScale != pulseScale ||
      old.busLat != busLat ||
      old.busLng != busLng;
}