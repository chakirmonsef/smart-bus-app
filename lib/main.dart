// ============================================================
// main.dart - Point d'entrée de l'application SmartBus
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/app_state.dart';
import 'utils/theme.dart';
import 'screens/ecran_accueil.dart';
import 'screens/ecran_recherche.dart';
import 'screens/ecran_suivi.dart';
import 'screens/ecran_notifications.dart';

/// Point d'entrée principal de l'application
void main() {
  runApp(
    // Provider : rend l'état global accessible dans tout l'arbre
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const SmartBusApp(),
    ),
  );
}

/// Widget racine de l'application
class SmartBusApp extends StatelessWidget {
  const SmartBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartBus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const NavigationPrincipale(),
    );
  }
}

/// Navigation principale avec barre du bas (Bottom Navigation Bar)
class NavigationPrincipale extends StatefulWidget {
  const NavigationPrincipale({super.key});

  @override
  State<NavigationPrincipale> createState() => _NavigationPrincipaleState();
}

class _NavigationPrincipaleState extends State<NavigationPrincipale> {
  // Indice de l'onglet actif
  int _ongletActif = 0;

  // Liste des écrans correspondant aux onglets
  final List<Widget> _ecrans = const [
    EcranAccueil(),          // Onglet 0 : Accueil
    EcranRecherche(),        // Onglet 1 : Recherche
    EcranSuivi(),            // Onglet 2 : Suivi GPS
    EcranNotifications(),    // Onglet 3 : Notifications
  ];

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();

    return Scaffold(
      // Corps : affiche l'écran actif
      body: IndexedStack(
        index: _ongletActif,
        children: _ecrans,
      ),

      // Barre de navigation du bas
      bottomNavigationBar: NavigationBar(
        selectedIndex: _ongletActif,
        onDestinationSelected: (index) {
          setState(() => _ongletActif = index);
        },
        destinations: [
          // Accueil
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),

          // Recherche
          const NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Recherche',
          ),

          // Suivi (avec badge si bus actif)
          NavigationDestination(
            icon: Badge(
              isLabelVisible: etat.busSuivi != null,
              label: const Text('●', style: TextStyle(fontSize: 6)),
              child: const Icon(Icons.gps_not_fixed),
            ),
            selectedIcon: const Icon(Icons.gps_fixed),
            label: 'Suivi',
          ),

          // Notifications (avec badge si non lues)
          NavigationDestination(
            icon: Badge(
              isLabelVisible: etat.notifications.isNotEmpty,
              label: Text('${etat.notifications.length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: const Icon(Icons.notifications),
            label: 'Alertes',
          ),
        ],
      ),

      // Snackbar de notification globale
      // (Affiché via NotificationService → AppState)
    );
  }
}