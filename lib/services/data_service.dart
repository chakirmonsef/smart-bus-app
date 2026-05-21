// ============================================================
// services/data_service.dart - Données réelles Rabat-Salé
// ============================================================

import 'dart:math';
import '../models/bus.dart';
import '../models/station.dart';
import '../utils/validators.dart';

/// Service qui fournit les données des stations et bus
/// Stations réelles de Rabat-Salé (STAREO / ALSA)
class DataService {
  static final Random _random = Random();

  // ─── Toutes les stations de Rabat-Salé ─────────────────────
  static List<Station> getToutesLesStations() {
    return [
      // ═══ RABAT - CENTRE-VILLE ═══════════════════════════
      Station(
        id: 'R01',
        nom: 'Bab Chellah',
        latitude: 34.0167,
        longitude: -6.8247,
        distanceMetres: 0,
        lignes: ['Bus 1', 'Bus 2', 'Bus 17'],
        busProchains: getBusPourStation('R01'),
      ),
      Station(
        id: 'R02',
        nom: 'Place des Nations Unies',
        latitude: 34.0197,
        longitude: -6.8393,
        distanceMetres: 0,
        lignes: ['Bus 1', 'Bus 4', 'Bus 6', 'Bus 30'],
        busProchains: getBusPourStation('R02'),
      ),
      Station(
        id: 'R03',
        nom: 'Avenue Mohammed V (Poste)',
        latitude: 34.0130,
        longitude: -6.8376,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 5', 'Bus 12'],
        busProchains: getBusPourStation('R03'),
      ),
      Station(
        id: 'R04',
        nom: 'Avenue Mohammed V (Parlement)',
        latitude: 34.0155,
        longitude: -6.8337,
        distanceMetres: 0,
        lignes: ['Bus 1', 'Bus 3', 'Bus 10'],
        busProchains: getBusPourStation('R04'),
      ),
      Station(
        id: 'R05',
        nom: 'Gare de Rabat-Ville',
        latitude: 34.0115,
        longitude: -6.8413,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 4', 'Bus 15', 'Bus 17'],
        busProchains: getBusPourStation('R05'),
      ),
      Station(
        id: 'R06',
        nom: 'Place Abraham Lincoln',
        latitude: 34.0076,
        longitude: -6.8476,
        distanceMetres: 0,
        lignes: ['Bus 3', 'Bus 7', 'Bus 16'],
        busProchains: getBusPourStation('R06'),
      ),
      Station(
        id: 'R07',
        nom: 'Avenue Hassan II (Centre)',
        latitude: 34.0205,
        longitude: -6.8421,
        distanceMetres: 0,
        lignes: ['Bus 1', 'Bus 6', 'Bus 9', 'Bus 30'],
        busProchains: getBusPourStation('R07'),
      ),
      Station(
        id: 'R08',
        nom: 'Rue Ghandi',
        latitude: 34.0088,
        longitude: -6.8502,
        distanceMetres: 0,
        lignes: ['Bus 8', 'Bus 14'],
        busProchains: getBusPourStation('R08'),
      ),
      Station(
        id: 'R09',
        nom: 'Bab Al Had',
        latitude: 34.0213,
        longitude: -6.8319,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 11', 'Bus 17'],
        busProchains: getBusPourStation('R09'),
      ),
      Station(
        id: 'R10',
        nom: 'Médina (Souk El Ghezel)',
        latitude: 34.0244,
        longitude: -6.8281,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 17'],
        busProchains: getBusPourStation('R10'),
      ),

      // ═══ RABAT - AGDAL ═══════════════════════════════════
      Station(
        id: 'R11',
        nom: 'Avenue Fal Ould Oumeir (Agdal)',
        latitude: 33.9940,
        longitude: -6.8532,
        distanceMetres: 0,
        lignes: ['Bus 3', 'Bus 13', 'Bus 16'],
        busProchains: getBusPourStation('R11'),
      ),
      Station(
        id: 'R12',
        nom: 'Place du Péage (Agdal)',
        latitude: 33.9960,
        longitude: -6.8553,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 13', 'Bus 20'],
        busProchains: getBusPourStation('R12'),
      ),
      Station(
        id: 'R13',
        nom: 'Avenue Ibn Sina (Agdal)',
        latitude: 33.9920,
        longitude: -6.8505,
        distanceMetres: 0,
        lignes: ['Bus 3', 'Bus 16', 'Bus 22'],
        busProchains: getBusPourStation('R13'),
      ),
      Station(
        id: 'R14',
        nom: 'Faculté de Médecine',
        latitude: 33.9896,
        longitude: -6.8590,
        distanceMetres: 0,
        lignes: ['Bus 13', 'Bus 22'],
        busProchains: getBusPourStation('R14'),
      ),
      Station(
        id: 'R15',
        nom: 'Institut Agronomique Hassan II',
        latitude: 33.9870,
        longitude: -6.8558,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 20'],
        busProchains: getBusPourStation('R15'),
      ),

      // ═══ RABAT - HASSAN / SOUISSI ════════════════════════
      Station(
        id: 'R16',
        nom: 'Tour Hassan',
        latitude: 34.0245,
        longitude: -6.8218,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 10', 'Bus 17'],
        busProchains: getBusPourStation('R16'),
      ),
      Station(
        id: 'R17',
        nom: 'Mausolée Mohammed V',
        latitude: 34.0239,
        longitude: -6.8222,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 17'],
        busProchains: getBusPourStation('R17'),
      ),
      Station(
        id: 'R18',
        nom: 'Souissi (Résidences)',
        latitude: 33.9990,
        longitude: -6.8295,
        distanceMetres: 0,
        lignes: ['Bus 10', 'Bus 18'],
        busProchains: getBusPourStation('R18'),
      ),
      Station(
        id: 'R19',
        nom: 'Avenue de la Victoire',
        latitude: 34.0100,
        longitude: -6.8270,
        distanceMetres: 0,
        lignes: ['Bus 10', 'Bus 17', 'Bus 18'],
        busProchains: getBusPourStation('R19'),
      ),
      Station(
        id: 'R20',
        nom: 'Bab Zaer (Route de Casablanca)',
        latitude: 33.9860,
        longitude: -6.8440,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 18', 'Bus 23'],
        busProchains: getBusPourStation('R20'),
      ),

      // ═══ RABAT - AKKARI / YOUSSOUFIA ════════════════════
      Station(
        id: 'R21',
        nom: 'Akkari (Terminus)',
        latitude: 34.0041,
        longitude: -6.8705,
        distanceMetres: 0,
        lignes: ['Bus 5', 'Bus 8', 'Bus 14'],
        busProchains: getBusPourStation('R21'),
      ),
      Station(
        id: 'R22',
        nom: 'Youssoufia (Marché)',
        latitude: 34.0020,
        longitude: -6.8650,
        distanceMetres: 0,
        lignes: ['Bus 8', 'Bus 14', 'Bus 21'],
        busProchains: getBusPourStation('R22'),
      ),
      Station(
        id: 'R23',
        nom: 'Quartier Orangers',
        latitude: 34.0075,
        longitude: -6.8610,
        distanceMetres: 0,
        lignes: ['Bus 5', 'Bus 14'],
        busProchains: getBusPourStation('R23'),
      ),
      Station(
        id: 'R24',
        nom: 'Quartier Aviation',
        latitude: 34.0055,
        longitude: -6.8574,
        distanceMetres: 0,
        lignes: ['Bus 8', 'Bus 21'],
        busProchains: getBusPourStation('R24'),
      ),

      // ═══ RABAT - HAY RIAD / RYAD ════════════════════════
      Station(
        id: 'R25',
        nom: 'Hay Riad (Centre Commercial)',
        latitude: 33.9730,
        longitude: -6.8648,
        distanceMetres: 0,
        lignes: ['Bus 6', 'Bus 20', 'Bus 23'],
        busProchains: getBusPourStation('R25'),
      ),
      Station(
        id: 'R26',
        nom: 'Hay Riad (Résidences)',
        latitude: 33.9750,
        longitude: -6.8600,
        distanceMetres: 0,
        lignes: ['Bus 20', 'Bus 23'],
        busProchains: getBusPourStation('R26'),
      ),
      Station(
        id: 'R27',
        nom: 'Avenue Annakhil (Hay Riad)',
        latitude: 33.9702,
        longitude: -6.8566,
        distanceMetres: 0,
        lignes: ['Bus 6', 'Bus 20'],
        busProchains: getBusPourStation('R27'),
      ),
      Station(
        id: 'R28',
        nom: 'Technopolis',
        latitude: 33.9644,
        longitude: -6.8527,
        distanceMetres: 0,
        lignes: ['Bus 20', 'Bus 23'],
        busProchains: getBusPourStation('R28'),
      ),

      // ═══ RABAT - OCÉAN / OUDAYAS ════════════════════════
      Station(
        id: 'R29',
        nom: 'Oudayas (Kasbah)',
        latitude: 34.0303,
        longitude: -6.8162,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 17'],
        busProchains: getBusPourStation('R29'),
      ),
      Station(
        id: 'R30',
        nom: 'Plage des Oudayas',
        latitude: 34.0328,
        longitude: -6.8128,
        distanceMetres: 0,
        lignes: ['Bus 17'],
        busProchains: getBusPourStation('R30'),
      ),
      Station(
        id: 'R31',
        nom: 'Avenue du Maréchal (Océan)',
        latitude: 34.0270,
        longitude: -6.8195,
        distanceMetres: 0,
        lignes: ['Bus 2', 'Bus 10'],
        busProchains: getBusPourStation('R31'),
      ),

      // ═══ RABAT - UNIVERSITÉ / CAMPUS ════════════════════
      Station(
        id: 'R32',
        nom: 'Université Mohammed V',
        latitude: 33.9870,
        longitude: -6.8530,
        distanceMetres: 0,
        lignes: ['Bus 3', 'Bus 7', 'Bus 22'],
        busProchains: getBusPourStation('R32'),
      ),
      Station(
        id: 'R33',
        nom: 'Faculté des Sciences',
        latitude: 33.9842,
        longitude: -6.8512,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 22'],
        busProchains: getBusPourStation('R33'),
      ),
      Station(
        id: 'R34',
        nom: 'Faculté des Lettres',
        latitude: 33.9858,
        longitude: -6.8468,
        distanceMetres: 0,
        lignes: ['Bus 3', 'Bus 22'],
        busProchains: getBusPourStation('R34'),
      ),
      Station(
        id: 'R35',
        nom: 'INPT (Télécommunications)',
        latitude: 33.9820,
        longitude: -6.8475,
        distanceMetres: 0,
        lignes: ['Bus 22'],
        busProchains: getBusPourStation('R35'),
      ),

      // ═══ RABAT - HÔPITAUX ═══════════════════════════════
      Station(
        id: 'R36',
        nom: 'Hôpital Ibn Sina (Entrée)',
        latitude: 34.0047,
        longitude: -6.8531,
        distanceMetres: 0,
        lignes: ['Bus 4', 'Bus 12', 'Bus 15'],
        busProchains: getBusPourStation('R36'),
      ),
      Station(
        id: 'R37',
        nom: 'Hôpital Avicenne',
        latitude: 34.0038,
        longitude: -6.8516,
        distanceMetres: 0,
        lignes: ['Bus 4', 'Bus 15'],
        busProchains: getBusPourStation('R37'),
      ),
      Station(
        id: 'R38',
        nom: 'Hôpital Moulay Youssef',
        latitude: 34.0194,
        longitude: -6.8458,
        distanceMetres: 0,
        lignes: ['Bus 6', 'Bus 12'],
        busProchains: getBusPourStation('R38'),
      ),

      // ═══ SALÉ - CENTRE ═══════════════════════════════════
      Station(
        id: 'S01',
        nom: 'Gare de Salé',
        latitude: 34.0384,
        longitude: -6.8067,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 30', 'Bus 33'],
        busProchains: getBusPourStation('S01'),
      ),
      Station(
        id: 'S02',
        nom: 'Place Bab Mrissa',
        latitude: 34.0412,
        longitude: -6.8115,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 30'],
        busProchains: getBusPourStation('S02'),
      ),
      Station(
        id: 'S03',
        nom: 'Avenue Hassan II (Salé)',
        latitude: 34.0355,
        longitude: -6.8035,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 33', 'Bus 35'],
        busProchains: getBusPourStation('S03'),
      ),
      Station(
        id: 'S04',
        nom: 'Médina de Salé (Bab Sebta)',
        latitude: 34.0394,
        longitude: -6.8089,
        distanceMetres: 0,
        lignes: ['Bus 30', 'Bus 33'],
        busProchains: getBusPourStation('S04'),
      ),
      Station(
        id: 'S05',
        nom: 'Marché Municipal de Salé',
        latitude: 34.0370,
        longitude: -6.8055,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 35'],
        busProchains: getBusPourStation('S05'),
      ),
      Station(
        id: 'S06',
        nom: 'Tribunal de Salé',
        latitude: 34.0340,
        longitude: -6.8010,
        distanceMetres: 0,
        lignes: ['Bus 33', 'Bus 35'],
        busProchains: getBusPourStation('S06'),
      ),

      // ═══ SALÉ - HAY SALAM / TABRIQUET ════════════════════
      Station(
        id: 'S07',
        nom: 'Hay Salam (Centre)',
        latitude: 34.0315,
        longitude: -6.7980,
        distanceMetres: 0,
        lignes: ['Bus 31', 'Bus 35', 'Bus 36'],
        busProchains: getBusPourStation('S07'),
      ),
      Station(
        id: 'S08',
        nom: 'Hay Salam (Marché)',
        latitude: 34.0290,
        longitude: -6.7945,
        distanceMetres: 0,
        lignes: ['Bus 31', 'Bus 36'],
        busProchains: getBusPourStation('S08'),
      ),
      Station(
        id: 'S09',
        nom: 'Tabriquet (Terminus)',
        latitude: 34.0250,
        longitude: -6.7910,
        distanceMetres: 0,
        lignes: ['Bus 31', 'Bus 36'],
        busProchains: getBusPourStation('S09'),
      ),
      Station(
        id: 'S10',
        nom: 'Hay Karima',
        latitude: 34.0278,
        longitude: -6.7870,
        distanceMetres: 0,
        lignes: ['Bus 36', 'Bus 38'],
        busProchains: getBusPourStation('S10'),
      ),

      // ═══ SALÉ - BETTANA / LAYAYDA ════════════════════════
      Station(
        id: 'S11',
        nom: 'Bettana (Entrée)',
        latitude: 34.0440,
        longitude: -6.7988,
        distanceMetres: 0,
        lignes: ['Bus 34', 'Bus 37'],
        busProchains: getBusPourStation('S11'),
      ),
      Station(
        id: 'S12',
        nom: 'Bettana (Centre)',
        latitude: 34.0465,
        longitude: -6.7960,
        distanceMetres: 0,
        lignes: ['Bus 34', 'Bus 37'],
        busProchains: getBusPourStation('S12'),
      ),
      Station(
        id: 'S13',
        nom: 'Layayda',
        latitude: 34.0510,
        longitude: -6.7890,
        distanceMetres: 0,
        lignes: ['Bus 37', 'Bus 40'],
        busProchains: getBusPourStation('S13'),
      ),
      Station(
        id: 'S14',
        nom: 'Hôpital de Salé (Régional)',
        latitude: 34.0350,
        longitude: -6.8020,
        distanceMetres: 0,
        lignes: ['Bus 33', 'Bus 34'],
        busProchains: getBusPourStation('S14'),
      ),

      // ═══ SALÉ - HOUARA / SIDI MOUSSA ════════════════════
      Station(
        id: 'S15',
        nom: 'Houara (Route principale)',
        latitude: 34.0560,
        longitude: -6.7820,
        distanceMetres: 0,
        lignes: ['Bus 40', 'Bus 41'],
        busProchains: getBusPourStation('S15'),
      ),
      Station(
        id: 'S16',
        nom: 'Sidi Moussa El Majdoub',
        latitude: 34.0612,
        longitude: -6.7775,
        distanceMetres: 0,
        lignes: ['Bus 41'],
        busProchains: getBusPourStation('S16'),
      ),

      // ═══ PONT HASSAN II / CONNEXION RABAT-SALÉ ════════
      Station(
        id: 'P01',
        nom: 'Pont Hassan II (Côté Rabat)',
        latitude: 34.0330,
        longitude: -6.8178,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 30', 'Bus 33'],
        busProchains: getBusPourStation('P01'),
      ),
      Station(
        id: 'P02',
        nom: 'Pont Hassan II (Côté Salé)',
        latitude: 34.0342,
        longitude: -6.8140,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 30', 'Bus 33'],
        busProchains: getBusPourStation('P02'),
      ),
      Station(
        id: 'P03',
        nom: 'Pont Moulay Hassan (Tramway)',
        latitude: 34.0211,
        longitude: -6.8175,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 15'],
        busProchains: getBusPourStation('P03'),
      ),

      // ═══ TRAMWAY T1 ══════════════════════════════════════
      Station(
        id: 'T01',
        nom: 'Tram - Hay Karima',
        latitude: 34.0270,
        longitude: -6.7890,
        distanceMetres: 0,
        lignes: ['Tram T1'],
        busProchains: getBusPourStation('T01'),
      ),
      Station(
        id: 'T02',
        nom: 'Tram - Bab Lamrissa',
        latitude: 34.0398,
        longitude: -6.8093,
        distanceMetres: 0,
        lignes: ['Tram T1'],
        busProchains: getBusPourStation('T02'),
      ),
      Station(
        id: 'T03',
        nom: 'Tram - Place du Maroc (Salé)',
        latitude: 34.0360,
        longitude: -6.8048,
        distanceMetres: 0,
        lignes: ['Tram T1'],
        busProchains: getBusPourStation('T03'),
      ),
      Station(
        id: 'T04',
        nom: 'Tram - Hassan (Rabat)',
        latitude: 34.0241,
        longitude: -6.8238,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 10'],
        busProchains: getBusPourStation('T04'),
      ),
      Station(
        id: 'T05',
        nom: 'Tram - Avenue Mohammed V',
        latitude: 34.0145,
        longitude: -6.8350,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 2', 'Bus 5'],
        busProchains: getBusPourStation('T05'),
      ),
      Station(
        id: 'T06',
        nom: 'Tram - Agdal (Gare)',
        latitude: 33.9955,
        longitude: -6.8558,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 3', 'Bus 13'],
        busProchains: getBusPourStation('T06'),
      ),
      Station(
        id: 'T07',
        nom: 'Tram - Nations Unies',
        latitude: 34.0195,
        longitude: -6.8390,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 1', 'Bus 6'],
        busProchains: getBusPourStation('T07'),
      ),
      Station(
        id: 'T08',
        nom: 'Tram - Ibn Tachfine',
        latitude: 34.0158,
        longitude: -6.8306,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 1'],
        busProchains: getBusPourStation('T08'),
      ),
      Station(
        id: 'T09',
        nom: 'Tram - Bab Chellah',
        latitude: 34.0172,
        longitude: -6.8248,
        distanceMetres: 0,
        lignes: ['Tram T1', 'Bus 17'],
        busProchains: getBusPourStation('T09'),
      ),

      // ═══ TRAMWAY T2 ══════════════════════════════════════
      Station(
        id: 'T10',
        nom: 'Tram - Technopolis',
        latitude: 33.9653,
        longitude: -6.8520,
        distanceMetres: 0,
        lignes: ['Tram T2', 'Bus 20'],
        busProchains: getBusPourStation('T10'),
      ),
      Station(
        id: 'T11',
        nom: 'Tram - Hay Riad',
        latitude: 33.9740,
        longitude: -6.8585,
        distanceMetres: 0,
        lignes: ['Tram T2', 'Bus 6', 'Bus 20'],
        busProchains: getBusPourStation('T11'),
      ),
      Station(
        id: 'T12',
        nom: 'Tram - Université Agdal',
        latitude: 33.9880,
        longitude: -6.8540,
        distanceMetres: 0,
        lignes: ['Tram T2', 'Bus 3', 'Bus 22'],
        busProchains: getBusPourStation('T12'),
      ),

      // ═══ RABAT - QUARTIERS PÉRIPHÉRIQUES ════════════════
      Station(
        id: 'R39',
        nom: 'Quartier Yacoub El Mansour',
        latitude: 34.0025,
        longitude: -6.8730,
        distanceMetres: 0,
        lignes: ['Bus 9', 'Bus 14', 'Bus 21'],
        busProchains: getBusPourStation('R39'),
      ),
      Station(
        id: 'R40',
        nom: 'Hay Nahda',
        latitude: 34.0098,
        longitude: -6.8788,
        distanceMetres: 0,
        lignes: ['Bus 9', 'Bus 21'],
        busProchains: getBusPourStation('R40'),
      ),
      Station(
        id: 'R41',
        nom: 'Hay Takadoum',
        latitude: 34.0142,
        longitude: -6.8712,
        distanceMetres: 0,
        lignes: ['Bus 9', 'Bus 24'],
        busProchains: getBusPourStation('R41'),
      ),
      Station(
        id: 'R42',
        nom: 'Hay Inbiaat',
        latitude: 34.0180,
        longitude: -6.8655,
        distanceMetres: 0,
        lignes: ['Bus 24'],
        busProchains: getBusPourStation('R42'),
      ),
      Station(
        id: 'R43',
        nom: 'Massira (Boulevard)',
        latitude: 34.0062,
        longitude: -6.8592,
        distanceMetres: 0,
        lignes: ['Bus 8', 'Bus 24'],
        busProchains: getBusPourStation('R43'),
      ),
      Station(
        id: 'R44',
        nom: 'Hay Al Farah',
        latitude: 34.0120,
        longitude: -6.8780,
        distanceMetres: 0,
        lignes: ['Bus 9', 'Bus 21'],
        busProchains: getBusPourStation('R44'),
      ),
      Station(
        id: 'R45',
        nom: 'Cité Portugaise',
        latitude: 34.0052,
        longitude: -6.8630,
        distanceMetres: 0,
        lignes: ['Bus 5', 'Bus 14'],
        busProchains: getBusPourStation('R45'),
      ),
      Station(
        id: 'R46',
        nom: 'Route de Casablanca (Km 7)',
        latitude: 33.9750,
        longitude: -6.8448,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 23'],
        busProchains: getBusPourStation('R46'),
      ),
      Station(
        id: 'R47',
        nom: 'Temara (Limite)',
        latitude: 33.9280,
        longitude: -6.9140,
        distanceMetres: 0,
        lignes: ['Bus 7', 'Bus 18'],
        busProchains: getBusPourStation('R47'),
      ),
      Station(
        id: 'R48',
        nom: 'Complexe Sportif Prince Moulay Abdellah',
        latitude: 34.0175,
        longitude: -6.8695,
        distanceMetres: 0,
        lignes: ['Bus 9', 'Bus 15'],
        busProchains: getBusPourStation('R48'),
      ),

      // ═══ SALÉ - EXTENSION NORD ═══════════════════════════
      Station(
        id: 'S17',
        nom: 'Salé Al Jadida',
        latitude: 34.0480,
        longitude: -6.7850,
        distanceMetres: 0,
        lignes: ['Bus 40', 'Bus 42'],
        busProchains: getBusPourStation('S17'),
      ),
      Station(
        id: 'S18',
        nom: 'Bouknadel',
        latitude: 34.0680,
        longitude: -6.7690,
        distanceMetres: 0,
        lignes: ['Bus 42'],
        busProchains: getBusPourStation('S18'),
      ),
      Station(
        id: 'S19',
        nom: 'Plage de Salé',
        latitude: 34.0444,
        longitude: -6.8010,
        distanceMetres: 0,
        lignes: ['Bus 34', 'Bus 37'],
        busProchains: getBusPourStation('S19'),
      ),
      Station(
        id: 'S20',
        nom: 'Municipalité de Salé',
        latitude: 34.0362,
        longitude: -6.8043,
        distanceMetres: 0,
        lignes: ['Bus 28', 'Bus 33', 'Bus 35'],
        busProchains: getBusPourStation('S20'),
      ),
    ];
  }

  // ─── Stations proches (triées par distance dans app_state) ─
  static List<Station> getStationsProches() {
    return getToutesLesStations();
  }

  // ─── Bus pour une station ────────────────────────────────
  static List<Bus> getBusPourStation(String stationId) {
    final Map<String, List<Map<String, dynamic>>> configs = {
      'R01': [
        {
          'id': 'B1_R01',
          'nom': 'Bus 1',
          'ligne': 'L1',
          'temps': 3,
          'passagers': 28,
          'cap': 60
        },
        {
          'id': 'B2_R01',
          'nom': 'Bus 2',
          'ligne': 'L2',
          'temps': 8,
          'passagers': 15,
          'cap': 60
        },
        {
          'id': 'B17_R01',
          'nom': 'Bus 17',
          'ligne': 'L17',
          'temps': 12,
          'passagers': 5,
          'cap': 40
        },
      ],
      'R02': [
        {
          'id': 'B1_R02',
          'nom': 'Bus 1',
          'ligne': 'L1',
          'temps': 4,
          'passagers': 42,
          'cap': 60
        },
        {
          'id': 'B4_R02',
          'nom': 'Bus 4',
          'ligne': 'L4',
          'temps': 7,
          'passagers': 18,
          'cap': 60
        },
        {
          'id': 'B30_R02',
          'nom': 'Bus 30',
          'ligne': 'L30',
          'temps': 10,
          'passagers': 35,
          'cap': 60
        },
      ],
      'R05': [
        {
          'id': 'B2_R05',
          'nom': 'Bus 2',
          'ligne': 'L2',
          'temps': 2,
          'passagers': 50,
          'cap': 60
        },
        {
          'id': 'B4_R05',
          'nom': 'Bus 4',
          'ligne': 'L4',
          'temps': 5,
          'passagers': 22,
          'cap': 60
        },
        {
          'id': 'B15_R05',
          'nom': 'Bus 15',
          'ligne': 'L15',
          'temps': 9,
          'passagers': 8,
          'cap': 40
        },
      ],
      'R07': [
        {
          'id': 'B1_R07',
          'nom': 'Bus 1',
          'ligne': 'L1',
          'temps': 6,
          'passagers': 38,
          'cap': 60
        },
        {
          'id': 'B6_R07',
          'nom': 'Bus 6',
          'ligne': 'L6',
          'temps': 11,
          'passagers': 12,
          'cap': 60
        },
        {
          'id': 'B30_R07',
          'nom': 'Bus 30',
          'ligne': 'L30',
          'temps': 14,
          'passagers': 28,
          'cap': 60
        },
      ],
      'R11': [
        {
          'id': 'B3_R11',
          'nom': 'Bus 3',
          'ligne': 'L3',
          'temps': 4,
          'passagers': 20,
          'cap': 60
        },
        {
          'id': 'B13_R11',
          'nom': 'Bus 13',
          'ligne': 'L13',
          'temps': 8,
          'passagers': 35,
          'cap': 60
        },
      ],
      'R16': [
        {
          'id': 'B2_R16',
          'nom': 'Bus 2',
          'ligne': 'L2',
          'temps': 5,
          'passagers': 25,
          'cap': 60
        },
        {
          'id': 'B17_R16',
          'nom': 'Bus 17',
          'ligne': 'L17',
          'temps': 9,
          'passagers': 10,
          'cap': 40
        },
      ],
      'R25': [
        {
          'id': 'B6_R25',
          'nom': 'Bus 6',
          'ligne': 'L6',
          'temps': 3,
          'passagers': 30,
          'cap': 60
        },
        {
          'id': 'B20_R25',
          'nom': 'Bus 20',
          'ligne': 'L20',
          'temps': 7,
          'passagers': 45,
          'cap': 60
        },
        {
          'id': 'B23_R25',
          'nom': 'Bus 23',
          'ligne': 'L23',
          'temps': 13,
          'passagers': 15,
          'cap': 60
        },
      ],
      'R32': [
        {
          'id': 'B3_R32',
          'nom': 'Bus 3',
          'ligne': 'L3',
          'temps': 5,
          'passagers': 40,
          'cap': 60
        },
        {
          'id': 'B7_R32',
          'nom': 'Bus 7',
          'ligne': 'L7',
          'temps': 10,
          'passagers': 22,
          'cap': 60
        },
        {
          'id': 'B22_R32',
          'nom': 'Bus 22',
          'ligne': 'L22',
          'temps': 15,
          'passagers': 8,
          'cap': 40
        },
      ],
      'R36': [
        {
          'id': 'B4_R36',
          'nom': 'Bus 4',
          'ligne': 'L4',
          'temps': 4,
          'passagers': 35,
          'cap': 60
        },
        {
          'id': 'B12_R36',
          'nom': 'Bus 12',
          'ligne': 'L12',
          'temps': 8,
          'passagers': 18,
          'cap': 60
        },
      ],
      'S01': [
        {
          'id': 'B28_S01',
          'nom': 'Bus 28',
          'ligne': 'L28',
          'temps': 3,
          'passagers': 45,
          'cap': 60
        },
        {
          'id': 'B30_S01',
          'nom': 'Bus 30',
          'ligne': 'L30',
          'temps': 6,
          'passagers': 30,
          'cap': 60
        },
        {
          'id': 'B33_S01',
          'nom': 'Bus 33',
          'ligne': 'L33',
          'temps': 11,
          'passagers': 12,
          'cap': 60
        },
      ],
      'S07': [
        {
          'id': 'B31_S07',
          'nom': 'Bus 31',
          'ligne': 'L31',
          'temps': 5,
          'passagers': 28,
          'cap': 60
        },
        {
          'id': 'B35_S07',
          'nom': 'Bus 35',
          'ligne': 'L35',
          'temps': 9,
          'passagers': 40,
          'cap': 60
        },
      ],
      'P01': [
        {
          'id': 'B28_P01',
          'nom': 'Bus 28',
          'ligne': 'L28',
          'temps': 2,
          'passagers': 55,
          'cap': 60
        },
        {
          'id': 'B30_P01',
          'nom': 'Bus 30',
          'ligne': 'L30',
          'temps': 5,
          'passagers': 38,
          'cap': 60
        },
        {
          'id': 'B33_P01',
          'nom': 'Bus 33',
          'ligne': 'L33',
          'temps': 8,
          'passagers': 20,
          'cap': 60
        },
      ],
      'P02': [
        {
          'id': 'B28_P02',
          'nom': 'Bus 28',
          'ligne': 'L28',
          'temps': 3,
          'passagers': 48,
          'cap': 60
        },
        {
          'id': 'B30_P02',
          'nom': 'Bus 30',
          'ligne': 'L30',
          'temps': 7,
          'passagers': 32,
          'cap': 60
        },
      ],
      'T05': [
        {
          'id': 'TR1_T05',
          'nom': 'Tram T1',
          'ligne': 'TR1',
          'temps': 2,
          'passagers': 70,
          'cap': 120
        },
        {
          'id': 'B2_T05',
          'nom': 'Bus 2',
          'ligne': 'L2',
          'temps': 6,
          'passagers': 35,
          'cap': 60
        },
        {
          'id': 'B5_T05',
          'nom': 'Bus 5',
          'ligne': 'L5',
          'temps': 10,
          'passagers': 15,
          'cap': 60
        },
      ],
      'T06': [
        {
          'id': 'TR1_T06',
          'nom': 'Tram T1',
          'ligne': 'TR1',
          'temps': 3,
          'passagers': 85,
          'cap': 120
        },
        {
          'id': 'TR2_T06',
          'nom': 'Tram T2',
          'ligne': 'TR2',
          'temps': 5,
          'passagers': 60,
          'cap': 120
        },
        {
          'id': 'B13_T06',
          'nom': 'Bus 13',
          'ligne': 'L13',
          'temps': 9,
          'passagers': 22,
          'cap': 60
        },
      ],
      'T11': [
        {
          'id': 'TR2_T11',
          'nom': 'Tram T2',
          'ligne': 'TR2',
          'temps': 4,
          'passagers': 95,
          'cap': 120
        },
        {
          'id': 'B6_T11',
          'nom': 'Bus 6',
          'ligne': 'L6',
          'temps': 8,
          'passagers': 28,
          'cap': 60
        },
        {
          'id': 'B20_T11',
          'nom': 'Bus 20',
          'ligne': 'L20',
          'temps': 12,
          'passagers': 40,
          'cap': 60
        },
      ],
      'T07': [
        {
          'id': 'TR1_T07',
          'nom': 'Tram T1',
          'ligne': 'TR1',
          'temps': 2,
          'passagers': 80,
          'cap': 120
        },
        {
          'id': 'B1_T07',
          'nom': 'Bus 1',
          'ligne': 'L1',
          'temps': 5,
          'passagers': 30,
          'cap': 60
        },
        {
          'id': 'B6_T07',
          'nom': 'Bus 6',
          'ligne': 'L6',
          'temps': 9,
          'passagers': 18,
          'cap': 60
        },
      ],
      'T12': [
        {
          'id': 'TR2_T12',
          'nom': 'Tram T2',
          'ligne': 'TR2',
          'temps': 3,
          'passagers': 65,
          'cap': 120
        },
        {
          'id': 'B3_T12',
          'nom': 'Bus 3',
          'ligne': 'L3',
          'temps': 7,
          'passagers': 25,
          'cap': 60
        },
      ],
    };

    final List<Map<String, dynamic>> stationConfigs = configs[stationId] ??
        [
          {
            'id': 'BD_$stationId',
            'nom': 'Bus Régional',
            'ligne': 'LR',
            'temps': _random.nextInt(10) + 3,
            'passagers': _random.nextInt(40) + 5,
            'cap': 60,
          },
        ];

    return stationConfigs
        .map((c) => Bus(
              id: c['id'],
              name: c['nom'],
              ligne: c['ligne'],
              tempsArrivee: (c['temps'] as int) + _random.nextInt(3),
              capaciteMax: c['cap'],
              passagersActuels:
                  ((c['passagers'] as int) + _random.nextInt(5) - 2)
                      .clamp(0, c['cap'] as int),
              statut: _random.nextDouble() > 0.15 ? 'À l\'heure' : 'En retard',
              // BUG FIX #1 : position GPS validée dans la zone Rabat-Salé
              // Le bruit est réduit à ±0.01° (~1km) et clampé dans les bornes
              latitude: GeoValidator.clampLat(
                  34.0209 + (_random.nextDouble() - 0.5) * 0.02),
              longitude: GeoValidator.clampLng(
                  -6.8343 + (_random.nextDouble() - 0.5) * 0.02),
              direction: _getDirection(c['ligne']),
              arrets: _getArrets(c['ligne']),
            ))
        .toList();
  }

  // ─── Destinations populaires ─────────────────────────────
  static List<String> getDestinationsPopulaires() {
    return [
      'Gare de Rabat-Ville',
      'Gare de Salé',
      'Université Mohammed V',
      'Hôpital Ibn Sina',
      'Tour Hassan',
      'Hay Riad (Centre Commercial)',
      'Médina de Rabat',
      'Médina de Salé',
      'Technopolis',
      'Place des Nations Unies',
      'Agdal (Centre)',
      'Pont Hassan II',
      'Faculté des Sciences',
      'Complexe Sportif Prince Moulay Abdellah',
      'Plage de Salé',
    ];
  }

  // ─── Directions par ligne ────────────────────────────────
  static String _getDirection(String ligne) {
    final Map<String, String> directions = {
      'L1': 'Vers Médina – Bab Chellah',
      'L2': 'Vers Oudayas – Tour Hassan',
      'L3': 'Vers Agdal – Université',
      'L4': 'Vers Hôpital Ibn Sina',
      'L5': 'Vers Akkari – Gare',
      'L6': 'Vers Hay Riad',
      'L7': 'Vers Temara – Casablanca',
      'L8': 'Vers Yacoub El Mansour',
      'L9': 'Vers Hay Nahda',
      'L10': 'Vers Souissi – Hassan',
      'L12': 'Vers Hôpitaux – Centre',
      'L13': 'Vers Agdal – Fac. Médecine',
      'L14': 'Vers Akkari – Youssoufia',
      'L15': 'Vers Gare – Hôpital',
      'L16': 'Vers Agdal – Dakhla',
      'L17': 'Vers Médina – Oudayas',
      'L18': 'Vers Souissi – Temara',
      'L20': 'Vers Technopolis – Hay Riad',
      'L21': 'Vers Yacoub – Massira',
      'L22': 'Vers Université – INPT',
      'L23': 'Vers Temara – Hay Riad',
      'L24': 'Vers Inbiaat – Takadoum',
      'L28': 'Vers Salé Centre – Rabat',
      'L30': 'Vers Salé Médina – Nations Unies',
      'L31': 'Vers Tabriquet – Hay Salam',
      'L33': 'Vers Salé Centre – Pont Hassan II',
      'L34': 'Vers Bettana – Plage Salé',
      'L35': 'Vers Hay Salam – Municipalité',
      'L36': 'Vers Hay Karima – Tabriquet',
      'L37': 'Vers Layayda – Bettana',
      'L40': 'Vers Houara – Salé Jadida',
      'L41': 'Vers Sidi Moussa – Houara',
      'L42': 'Vers Bouknadel – Kénitra',
      'TR1': 'Tram T1 – Hay Karima → Agdal',
      'TR2': 'Tram T2 – Hay Riad → Technopolis',
      'LR': 'Vers Centre Rabat-Salé',
    };
    return directions[ligne] ?? 'Direction inconnue';
  }

  // ─── Arrêts par ligne ────────────────────────────────────
  static List<String> _getArrets(String ligne) {
    final Map<String, List<String>> arrets = {
      'L1': [
        'Bab Chellah',
        'Av. Mohammed V',
        'Nations Unies',
        'Av. Hassan II',
        'Akkari',
        'Terminus'
      ],
      'L2': [
        'Oudayas',
        'Tour Hassan',
        'Av. Mohammed V',
        'Gare Rabat-Ville',
        'Agdal',
        'Terminus'
      ],
      'L3': [
        'Agdal Centre',
        'Fal Ould Oumeir',
        'Université',
        'Fac. Sciences',
        'INPT',
        'Terminus'
      ],
      'L4': [
        'Place Nations',
        'Gare',
        'Hôp. Ibn Sina',
        'Avicenne',
        'Agdal',
        'Terminus'
      ],
      'L5': [
        'Gare',
        'Akkari',
        'Orangers',
        'Aviation',
        'Cité Port.',
        'Terminus'
      ],
      'L6': [
        'Av. Hassan II',
        'Hôp. Moulay Y.',
        'Hay Riad',
        'Annakhil',
        'Technopolis',
        'Terminus'
      ],
      'L7': ['Bab Zaer', 'Route Casa', 'Km 7', 'Temara', 'Terminus'],
      'L8': [
        'Akkari',
        'Youssoufia',
        'Massira',
        'Ya. El Mansour',
        'Aviation',
        'Terminus'
      ],
      'L9': [
        'Ya. El Mansour',
        'Hay Nahda',
        'Takadoum',
        'Inbiaat',
        'Hay Farah',
        'Terminus'
      ],
      'L10': ['Hassan', 'Souissi', 'Victoire', 'Océan', 'Terminus'],
      'L12': [
        'Nations Unies',
        'Hôp. Ibn Sina',
        'Hôp. Moulay Y.',
        'Centre',
        'Terminus'
      ],
      'L13': ['Agdal', 'Fac. Médecine', 'IAV Hassan II', 'Terminus'],
      'L17': [
        'Bab Chellah',
        'Tour Hassan',
        'Mausolée',
        'Oudayas',
        'Plage',
        'Terminus'
      ],
      'L20': [
        'Hay Riad',
        'Annakhil',
        'Technopolis',
        'Fac. Sciences',
        'Terminus'
      ],
      'L22': ['Agdal', 'Université', 'Fac. Lettres', 'INPT', 'Terminus'],
      'L28': [
        'Gare Salé',
        'Bab Mrissa',
        'Pont Hassan',
        'Nations Unies',
        'Médina Rabat',
        'Terminus'
      ],
      'L30': [
        'Médina Salé',
        'Place Maroc',
        'Pont Hassan',
        'Av. Hassan II',
        'Gare Rabat',
        'Terminus'
      ],
      'L31': ['Hay Salam', 'Tabriquet', 'Terminus'],
      'L33': [
        'Av. Hassan II Salé',
        'Tribunal Salé',
        'Pont Hassan',
        'Bab Chellah',
        'Terminus'
      ],
      'L35': ['Municipalité Salé', 'Hay Salam', 'Tabriquet', 'Terminus'],
      'TR1': [
        'Hay Karima',
        'Tabriquet',
        'Bab Lamrissa',
        'Place Maroc',
        'Pont Hassan',
        'Bab Chellah',
        'Hassan',
        'Av. Mohammed V',
        'Nations Unies',
        'Agdal',
        'Terminus'
      ],
      'TR2': [
        'Hay Riad',
        'Annakhil',
        'Univ. Agdal',
        'Fac. Sciences',
        'Technopolis',
        'Terminus'
      ],
      'LR': ['Départ', 'Arrêt 1', 'Centre', 'Terminus'],
    };
    return arrets[ligne] ?? ['Départ', 'Arrêt 1', 'Arrêt 2', 'Terminus'];
  }

  // ─── BUG FIX #2 : Filtrage strict par ligne ──────────────────
  /// Retourne uniquement les bus appartenant à la ligne spécifiée.
  /// La comparaison est normalisée : "Bus 9" == "L9" == "9"
  static List<Bus> filtrerParLigne(List<Bus> bus, String ligneActive) {
    if (ligneActive.isEmpty) return bus;
    return bus
        .where((b) =>
            LigneValidator.appartientALigne(b.ligne, ligneActive) ||
            LigneValidator.appartientALigne(b.name, ligneActive))
        .toList();
  }

  // ─── BUG FIX #4 : Validation complète d'un bus ───────────────
  /// Retourne true si le bus a des données cohérentes
  static bool estBusValide(Bus bus, {String? ligneAttendue}) {
    // Vérif coordonnées
    if (!GeoValidator.estValide(bus.latitude, bus.longitude)) return false;
    // Vérif ligne si filtre actif
    if (ligneAttendue != null && ligneAttendue.isNotEmpty) {
      if (!LigneValidator.appartientALigne(bus.ligne, ligneAttendue) &&
          !LigneValidator.appartientALigne(bus.name, ligneAttendue)) {
        return false;
      }
    }
    // Vérif données de base
    if (bus.id.isEmpty || bus.tempsArrivee < 0) return false;
    return true;
  }

  /// Simule une mise à jour GPS du bus (mouvement simulé)
  static Map<String, double> simulerPositionGPS(Bus bus, int secondes) {
    final vitesse = 0.00008;
    return {
      'lat': bus.latitude +
          vitesse * secondes * (0.5 + _random.nextDouble() * 0.5),
      'lng': bus.longitude + vitesse * secondes * 0.5,
    };
  }

  // FIX: Simule le bus se déplaçant progressivement vers la position de l'utilisateur
  // au lieu de toujours se déplacer vers le Nord-Est
  static Map<String, double> simulerPositionVersUtilisateur(
    Bus bus,
    double userLat,
    double userLng,
    int secondesRestants,
  ) {
    if (secondesRestants <= 0) {
      return {'lat': userLat, 'lng': userLng};
    }

    // Progression : 0 = position initiale du bus, 1 = position utilisateur
    final totalSecondes = bus.tempsArrivee * 60.0;
    final progression =
        ((totalSecondes - secondesRestants) / totalSecondes).clamp(0.0, 1.0);

    // Interpolation linéaire + léger bruit aléatoire pour le réalisme
    final bruit = (_random.nextDouble() - 0.5) * 0.0005;
    return {
      'lat': bus.latitude + (userLat - bus.latitude) * progression + bruit,
      'lng': bus.longitude + (userLng - bus.longitude) * progression + bruit,
    };
  }
}
