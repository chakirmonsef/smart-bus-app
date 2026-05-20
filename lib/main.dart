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

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const SmartBusApp(),
    ),
  );
}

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

class NavigationPrincipale extends StatefulWidget {
  const NavigationPrincipale({super.key});

  @override
  State<NavigationPrincipale> createState() => _NavigationPrincipaleState();
}

class _NavigationPrincipaleState extends State<NavigationPrincipale> {
  int _ongletActif = 0;

  final List<Widget> _ecrans = const [
    EcranAccueil(),
    EcranRecherche(),
    EcranSuivi(),
    EcranNotifications(),
  ];

  @override
  Widget build(BuildContext context) {
    final etat = context.watch<AppState>();

    return Scaffold(
      body: IndexedStack(
        index: _ongletActif,
        children: _ecrans,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _ongletActif,
        onDestinationSelected: (index) {
          // FIX: marquer les notifications comme lues quand on ouvre l'onglet
          if (index == 3) {
            etat.marquerNotificationsLues();
          }
          setState(() => _ongletActif = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Recherche',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: etat.busSuivi != null,
              label: const Text('●', style: TextStyle(fontSize: 6)),
              child: const Icon(Icons.gps_not_fixed),
            ),
            selectedIcon: const Icon(Icons.gps_fixed),
            label: 'Suivi',
          ),
          // FIX: badge affiche uniquement les notifications NON LUES
          NavigationDestination(
            icon: Badge(
              isLabelVisible: etat.notificationsNonLues > 0,
              label: Text('${etat.notificationsNonLues}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: const Icon(Icons.notifications),
            label: 'Alertes',
          ),
        ],
      ),
    );
  }
}
