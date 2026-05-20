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
  final _departFocus = FocusNode();
  final _destinationFocus = FocusNode();

  List<String> _suggestions = [];
  bool _afficherSuggestions = false;
  bool _estChampDestination = false;

  @override
  void initState() {
    super.initState();

    // FIX: Lecture sécurisée de l'AppState dans initState via addPostFrameCallback
    // pour éviter les accès au context avant que le widget soit dans l'arbre
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final etat = context.read<AppState>();
      _departController.text =
          widget.departInitial ?? etat.positionActuelle;
    });
  }

  @override
  void dispose() {
    _departController.dispose();
    _destinationController.dispose();
    _departFocus.dispose();
    _destinationFocus.dispose();
    super.dispose();
  }

  void _afficherAutocompletion(String valeur, bool estDestination) {
    // FIX: Réinitialise les suggestions de l'autre champ lors du changement
    setState(() {
      _estChampDestination = estDestination;
      final toutes = DataService.getDestinationsPopulaires();
      if (valeur.length >= 2) {
        _suggestions = toutes
            .where((d) => d.toLowerCase().contains(valeur.toLowerCase()))
            .toList();
        _afficherSuggestions = _suggestions.isNotEmpty;
      } else if (valeur.isEmpty) {
        _suggestions = List.from(toutes);
        _afficherSuggestions = true;
      } else {
        _suggestions = [];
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
      _suggestions = [];
      _afficherSuggestions = false;
    });
    // FIX: Déplace le focus vers le champ suivant après sélection
    if (!_estChampDestination) {
      _destinationFocus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _rechercherTrajet() async {
    if (_departController.text.trim().isEmpty ||
        _destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le départ et la destination'),
          backgroundColor: AppColors.attention,
        ),
      );
      return;
    }

    // FIX: Ferme le clavier avant la recherche
    FocusScope.of(context).unfocus();

    final etat = context.read<AppState>();

    await etat.rechercherTrajet(
      _departController.text.trim(),
      _destinationController.text.trim(),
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
                _ChampRecherche(
                  controller: _departController,
                  focusNode: _departFocus,
                  label: 'Point de départ',
                  icone: Icons.my_location,
                  couleurIcone: AppColors.accent,
                  onChanged: (v) => _afficherAutocompletion(v, false),
                  onTap: () => _afficherAutocompletion(
                    _departController.text,
                    false,
                  ),
                ),

                Row(
                  children: [
                    const SizedBox(width: 24),
                    Container(
                      width: 2,
                      height: 20,
                      color: Colors.white.withOpacity(0.3),
                    ),
                    const Spacer(),
                    // FIX: Inverser efface aussi les suggestions
                    IconButton(
                      icon: const Icon(Icons.swap_vert, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          final temp = _departController.text;
                          _departController.text = _destinationController.text;
                          _destinationController.text = temp;
                          _afficherSuggestions = false;
                          _suggestions = [];
                        });
                      },
                      tooltip: 'Inverser',
                    ),
                  ],
                ),

                _ChampRecherche(
                  controller: _destinationController,
                  focusNode: _destinationFocus,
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

          // ── Destinations populaires ─────────────────────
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
                                  setState(() {
                                    _afficherSuggestions = false;
                                    _suggestions = [];
                                  });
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
    if (d.contains('université') || d.contains('faculté') || d.contains('inpt'))
      return Icons.school;
    if (d.contains('hôpital')) return Icons.local_hospital;
    if (d.contains('stade') || d.contains('sportif')) return Icons.sports_soccer;
    if (d.contains('plage')) return Icons.beach_access;
    if (d.contains('centre') || d.contains('commercial'))
      return Icons.shopping_bag;
    if (d.contains('tram')) return Icons.tram;
    return Icons.place;
  }
}

// ─── Champ de recherche stylisé ────────────────────────────
class _ChampRecherche extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final IconData icone;
  final Color couleurIcone;
  final Function(String) onChanged;
  final VoidCallback onTap;

  const _ChampRecherche({
    required this.controller,
    required this.focusNode,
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
      focusNode: focusNode,
      style: const TextStyle(color: AppColors.primaire, fontSize: 15),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: Icon(icone, color: couleurIcone),
        // FIX: Bouton clear pour vider le champ rapidement
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              )
            : null,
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
