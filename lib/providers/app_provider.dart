import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/jugador.dart';
import '../models/partido.dart';
import '../models/alineacion.dart';
import '../models/campeonato.dart';

class AppProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Nombre del equipo (persistido en SharedPreferences)
  String _teamName = '';
  String get teamName => _teamName;

  List<String> _teamNames = [];
  List<String> get teamNames => _teamNames;

  // Configuración de Sonido de teclas
  bool _keypadSoundEnabled = false;
  bool get keypadSoundEnabled => _keypadSoundEnabled;

  // Listas de Cache
  List<Jugador> _jugadores = [];
  List<Jugador> get jugadores => _jugadores;

  List<Partido> _partidos = [];
  List<Partido> get partidos => _partidos;

  List<Alineacion> _alineaciones = [];
  List<Alineacion> get alineaciones => _alineaciones;

  List<Campeonato> _campeonatos = [];
  List<Campeonato> get campeonatos => _campeonatos;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Initialize: load team name from prefs and all data from DB
  Future<void> initialize() async {
    // DO NOT call notifyListeners() here — called during initState → crashes
    _isLoading = true;

    // Load team name and sound settings from shared preferences
    final prefs = await SharedPreferences.getInstance();
    _teamName = prefs.getString('team_name') ?? '';
    _teamNames = prefs.getStringList('team_names_list') ?? [];
    _keypadSoundEnabled = prefs.getBool('keypad_sound_enabled') ?? false;

    if (_teamName.isNotEmpty) {
      if (!_teamNames.contains(_teamName)) {
        _teamNames.add(_teamName);
        await prefs.setStringList('team_names_list', _teamNames);
      }
      await _db.switchDatabase(_teamName);
    }

    // Force DB initialization
    await _db.database;

    await refreshJugadores();
    await refreshPartidos();
    await refreshAlineaciones();
    await refreshCampeonatos();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> setKeypadSoundEnabled(bool value) async {
    _keypadSoundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('keypad_sound_enabled', value);
    notifyListeners();
  }

  void playClickSound() {
    if (_keypadSoundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  /// Save team name
  Future<void> setTeamName(String name) async {
    _teamName = name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('team_name', _teamName);
    
    if (_teamName.isNotEmpty) {
      if (!_teamNames.contains(_teamName)) {
        _teamNames.add(_teamName);
        await prefs.setStringList('team_names_list', _teamNames);
      }
      await _db.switchDatabase(_teamName);
    }
    
    await refreshJugadores();
    await refreshPartidos();
    await refreshAlineaciones();
    await refreshCampeonatos();
    
    notifyListeners();
  }

  // --- CRUD JUGADORES ---
  Future<void> refreshJugadores() async {
    _jugadores = await _db.getJugadores();
    notifyListeners();
  }

  Future<bool> addJugador(Jugador jugador) async {
    final id = await _db.insertJugador(jugador);
    if (id > 0) {
      await refreshJugadores();
      return true;
    }
    return false;
  }

  Future<bool> editJugador(Jugador jugador) async {
    final res = await _db.updateJugador(jugador);
    if (res > 0) {
      await refreshJugadores();
      return true;
    }
    return false;
  }

  Future<bool> removeJugador(int id) async {
    final res = await _db.deleteJugador(id);
    if (res > 0) {
      await refreshJugadores();
      return true;
    }
    return false;
  }

  // --- CRUD PARTIDOS ---
  Future<void> refreshPartidos() async {
    _partidos = await _db.getPartidos();
    notifyListeners();
  }

  Future<bool> addPartido(Partido partido) async {
    final id = await _db.insertPartido(partido);
    if (id > 0) {
      await refreshPartidos();
      return true;
    }
    return false;
  }

  Future<bool> editPartido(Partido partido) async {
    final res = await _db.updatePartido(partido);
    if (res > 0) {
      await refreshPartidos();
      return true;
    }
    return false;
  }

  // --- ASISTENCIAS Y ESTADISTICAS DE PARTIDOS ---
  Future<void> guardarAsistenciaYEstadisticas({
    required int partidoId,
    required List<AsistenciaPartido> asistencias,
    required List<EstadisticaJugadorPartido> estadisticas,
    required int golesFavor,
    required int golesContra,
  }) async {
    _isLoading = true;
    notifyListeners();

    // 1. Registrar Asistencia en DB
    await _db.registrarAsistencias(partidoId, asistencias);

    // 2. Registrar Estadísticas en DB
    await _db.registrarEstadisticasPartido(partidoId, estadisticas);

    // 3. Obtener el partido y marcarlo como finalizado con su marcador
    final partidoIndex = _partidos.indexWhere((p) => p.id == partidoId);
    if (partidoIndex != -1) {
      final p = _partidos[partidoIndex].copyWith(
        golesFavor: golesFavor,
        golesContra: golesContra,
        finalizado: true,
      );
      await _db.updatePartido(p);
    }

    // 4. Consolidar estadísticas acumuladas históricas en los jugadores
    await _db.consolidarEstadisticasJugadores();

    // 5. Refrescar datos
    await refreshJugadores();
    await refreshPartidos();

    _isLoading = false;
    notifyListeners();
  }

  Future<List<AsistenciaPartido>> getAsistenciasPartido(int partidoId) async {
    return await _db.getAsistencias(partidoId);
  }

  Future<List<EstadisticaJugadorPartido>> getEstadisticasPartido(int partidoId) async {
    return await _db.getEstadisticasPartido(partidoId);
  }

  // --- CRUD ALINEACIONES ---
  Future<void> refreshAlineaciones() async {
    _alineaciones = await _db.getAlineaciones();
    notifyListeners();
  }

  Future<bool> addAlineacion(Alineacion alineacion, List<PosicionAlineacion> posiciones) async {
    final id = await _db.insertAlineacion(alineacion, posiciones);
    if (id > 0) {
      await refreshAlineaciones();
      return true;
    }
    return false;
  }

  Future<List<PosicionAlineacion>> loadPosicionesAlineacion(int alineacionId) async {
    return await _db.getPosicionesAlineacion(alineacionId);
  }

  Future<bool> removeAlineacion(int id) async {
    final res = await _db.deleteAlineacion(id);
    if (res > 0) {
      await refreshAlineaciones();
      return true;
    }
    return false;
  }

  // --- CRUD CAMPEONATOS ---
  Future<void> refreshCampeonatos() async {
    _campeonatos = await _db.getCampeonatos();
    notifyListeners();
  }

  Future<bool> addCampeonato(Campeonato campeonato) async {
    final id = await _db.insertCampeonato(campeonato);
    if (id > 0) { await refreshCampeonatos(); return true; }
    return false;
  }

  Future<bool> editCampeonato(Campeonato campeonato) async {
    final res = await _db.updateCampeonato(campeonato);
    if (res > 0) { await refreshCampeonatos(); return true; }
    return false;
  }

  Future<bool> removeCampeonato(int id) async {
    final res = await _db.deleteCampeonato(id);
    if (res > 0) { await refreshCampeonatos(); return true; }
    return false;
  }

  // --- ESTADÍSTICAS GLOBALES CALCULADAS ---
  
  List<Jugador> get rankingGoleadores {
    final list = List<Jugador>.from(_jugadores);
    list.sort((a, b) => b.goles.compareTo(a.goles));
    return list;
  }

  List<Jugador> get rankingAsistidores {
    final list = List<Jugador>.from(_jugadores);
    list.sort((a, b) => b.asistencias.compareTo(a.asistencias));
    return list;
  }

  List<Jugador> get rankingTarjetas {
    final list = List<Jugador>.from(_jugadores);
    list.sort((a, b) {
      // Ponderación de tarjetas: Rojas valen más en el ranking de indisciplina
      final scoreA = a.amarillas + (a.rojas * 3);
      final scoreB = b.amarillas + (b.rojas * 3);
      return scoreB.compareTo(scoreA);
    });
    return list;
  }

  List<Jugador> get rankingAsistencia {
    final list = List<Jugador>.from(_jugadores);
    list.sort((a, b) => b.porcentajeAsistencia.compareTo(a.porcentajeAsistencia));
    return list;
  }

  // MVP del Mes (Ponderación deportiva):
  // Goles * 3 + Asistencias * 2 + (Partidos Jugados * 1) - Amarillas * 1 - Rojas * 3
  Jugador? get mejorJugadorDelMes {
    if (_jugadores.isEmpty) return null;
    
    Jugador? mvp;
    double maxScore = -999.0;
    
    for (var j in _jugadores) {
      final score = (j.goles * 3.0) + (j.asistencias * 2.0) + (j.jugados * 1.0) - (j.amarillas * 0.5) - (j.rojas * 2.0);
      if (score > maxScore && (j.jugados > 0)) {
        maxScore = score;
        mvp = j;
      }
    }
    return mvp;
  }

  // Totales del Equipo
  int get totalGolesEquipo {
    return _jugadores.fold(0, (sum, j) => sum + j.goles);
  }

  int get totalPartidosFinalizados {
    return _partidos.where((p) => p.finalizado).length;
  }

  double get promedioAsistenciaEquipo {
    if (_jugadores.isEmpty) return 0.0;
    final totalPorcentajes = _jugadores.fold(0.0, (sum, j) => sum + j.porcentajeAsistencia);
    return totalPorcentajes / _jugadores.length;
  }
}
