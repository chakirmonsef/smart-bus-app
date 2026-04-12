// ============================================================
// screens/ecran_recherche.dart - Écran de recherche de trajet
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/data_service.dart';
import '../utils/theme.dart';
import '../widgets/widgets_communs.dart';
import 'ecran_resultats.dart';

class EcranRecherche extends StatefulWidget {
  final String? departInitial;

  const EcranRecherche({super.key, this.departInitial});

  @override
  State<EcranRecherche> createState() => _EcranRechercheState();
}

class _EcranRechercheState extends State<EcranRecherche> {
  final _departController = TextEditingController();
  final _destinationController = TextEditingController();
  final List<String> _suggestions = [];
  bool _afficherSuggestions = false;
  bool _estChampDestination = false;

  @override
  void initState() {
    super.initState();
    final etat = context.read<AppState>();

    // Pré-remplit le départ si fourni
    _departController.text = widget.departInitial ?? etat.positionActuelle;
  }

  @override
  void dispose() {
    _departController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _afficherAutocompletion(String valeur, bool estDestination) {
    setState(() {
      _estChampDestination = estDestination;
      final toutes = DataService.getDestinationsPopulaires();
      if (valeur.length >= 2) {
        _suggestions.clear();
        _suggestions.addAll(
          toutes.where((d) => d.toLowerCase().contains(valeur.toLowerCase())),
        );
        _afficherSuggestions = _suggestions.isNotEmpty;
      } else if (valeur.isEmpty) {
        _suggestions.clear();
        _suggestions.addAll(toutes);
        _afficherSuggestions = true;
      } else {
        _afficherSuggestions = false;
      }
    });
  }

  void _selectionnerSuggestion(String valeur) {
    setState(() {
      if (_estChampDestination) {
        _destinationController.text = valeur;
      } else {
        _departController.text = valeur;
      }
      _afficherSuggestions = false;
    });
  }

  Future<void> _rechercherTrajet() async {
    if (_departController.text.isEmpty || _destinationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le départ et la destination'),
          backgroundColor: AppColors.attention,
        ),
      );
      return;
    }

    final etat = context.read<AppState>();

    // Lance la recherche
    await etat.rechercherTrajet(
      _departController.text,
      _destinationController.text,
    );

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EcranResultats()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planifier un trajet'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ── Formulaire de recherche ─────────────────────
          Container(
            color: AppColors.primaire,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              children: [
                // Champ départ
                _ChampRecherche(
                  controller: _departController,
                  label: 'Point de départ',
                  icone: Icons.my_location,
                  couleurIcone: AppColors.accent,
                  onChanged: (v) => _afficherAutocompletion(v, false),
                  onTap: () => _afficherAutocompletion(
                    _departController.text,
                    false,
                  ),
                ),

                // Ligne de connexion + bouton inverser
                Row(
                  children: [
                    const SizedBox(width: 24),
                    Container(
                      width: 2,
                      height: 20,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.swap_vert, color: Colors.white),
                      onPressed: () {
                        final temp = _departController.text;
                        _departController.text = _destinationController.text;
                        _destinationController.text = temp;
                      },
                      tooltip: 'Inverser',
                    ),
                  ],
                ),

                // Champ destination
                _ChampRecherche(
                  controller: _destinationController,
                  label: 'Destination',
                  icone: Icons.location_on,
                  couleurIcone: AppColors.danger,
                  onChanged: (v) => _afficherAutocompletion(v, true),
                  onTap: () => _afficherAutocompletion(
                    _destinationController.text,
                    true,
                  ),
                ),

                const SizedBox(height: 16),

                // Bouton rechercher
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: etat.chargement ? null : _rechercherTrajet,
                    icon: etat.chargement
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search),
                    label: Text(etat.chargement
                        ? 'Recherche en cours...'
                        : 'Trouver le meilleur bus'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.primaire,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Suggestions ─────────────────────────────────
          if (_afficherSuggestions)
            Expanded(
              child: Container(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _estChampDestination
                            ? 'Destinations suggérées'
                            : 'Points de départ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaire,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _suggestions.length,
                        itemBuilder: (ctx, i) => ListTile(
                          leading: Icon(
                            _obtenirIconeSuggestion(_suggestions[i]),
                            color: AppColors.secondaire,
                          ),
                          title: Text(_suggestions[i]),
                          onTap: () => _selectionnerSuggestion(_suggestions[i]),
                          trailing: const Icon(
                            Icons.north_west,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Trajets récents (si pas de suggestions) ─────
          if (!_afficherSuggestions)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TitreSectionWidget(
                      titre: 'Destinations populaires',
                      sousTitre: 'Appuyez pour sélectionner',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: DataService.getDestinationsPopulaires()
                          .take(8)
                          .map((dest) => _ChipDestination(
                                destination: dest,
                                onTap: () {
                                  _destinationController.text = dest;
                                  setState(() {});
                                },
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _obtenirIconeSuggestion(String dest) {
    final d = dest.toLowerCase();
    if (d.contains('gare')) return Icons.train;
    if (d.contains('aéroport')) return Icons.flight;
    if (d.contains('université')) return Icons.school;
    if (d.contains('hôpital')) return Icons.local_hospital;
    if (d.contains('stade')) return Icons.sports_soccer;
    if (d.contains('plage')) return Icons.beach_access;
    if (d.contains('centre') || d.contains('commercial'))
      return Icons.shopping_bag;
    return Icons.place;
  }
}

// ─── Champ de recherche stylisé ────────────────────────────
class _ChampRecherche extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icone;
  final Color couleurIcone;
  final Function(String) onChanged;
  final VoidCallback onTap;

  const _ChampRecherche({
    required this.controller,
    required this.label,
    required this.icone,
    required this.couleurIcone,
    required this.onChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: AppColors.primaire, fontSize: 15),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: Icon(icone, color: couleurIcone),
        fillColor: Colors.white,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      onChanged: onChanged,
      onTap: onTap,
    );
  }
}

// ─── Chip de destination populaire ────────────────────────
class _ChipDestination extends StatelessWidget {
  final String destination;
  final VoidCallback onTap;

  const _ChipDestination({
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(destination),
      avatar: const Icon(Icons.place, size: 16),
      onPressed: onTap,
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.secondaire),
      labelStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.primaire,
      ),
    );
  }
}
