import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/jugador.dart';
import '../models/partido.dart';
import '../models/alineacion.dart';
import '../models/campeonato.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Dual mode: si SQLite falla (e.g. en web sin configurar FFI), usamos persistencia en memoria.
  bool _useInMemoryFallback = false;
  
  // Tablas en memoria fallback
  final List<Map<String, dynamic>> _memJugadores = [];
  final List<Map<String, dynamic>> _memPartidos = [];
  final List<Map<String, dynamic>> _memAsistencias = [];
  final List<Map<String, dynamic>> _memPartidoEstadisticas = [];
  final List<Map<String, dynamic>> _memAlineaciones = [];
  final List<Map<String, dynamic>> _memPosicionesAlineacion = [];
  final List<Map<String, dynamic>> _memCampeonatos = [];
  String _dbName = 'vskafutbol.db';

  Future<void> switchDatabase(String teamName) async {
    final sanitizedName = teamName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_').toLowerCase();
    _dbName = 'vsk_$sanitizedName.db';
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    _memJugadores.clear();
    _memPartidos.clear();
    _memAsistencias.clear();
    _memPartidoEstadisticas.clear();
    _memAlineaciones.clear();
    _memPosicionesAlineacion.clear();
    _memCampeonatos.clear();
  }

  DatabaseHelper._init() {
    // Si estamos en Web, forzar fallback de memoria inmediatamente
    if (kIsWeb) {
      _useInMemoryFallback = true;
    }
  }

  Future<Database?> get database async {
    if (_useInMemoryFallback) return null;
    if (_database != null) return _database;

    try {
      _database = await _initDB(_dbName);
      return _database;
    } catch (e) {
      debugPrint('Error al inicializar SQLite: $e. Usando fallback en memoria.');
      _useInMemoryFallback = true;
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add telefono column if upgrading from v1
      try {
        await db.execute('ALTER TABLE jugadores ADD COLUMN telefono TEXT NOT NULL DEFAULT ""');
      } catch (_) {}
      // Add campeonatos table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS campeonatos (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT NOT NULL,
          fecha_inicio TEXT NOT NULL,
          fecha_fin TEXT NOT NULL,
          descripcion TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE jugadores ADD COLUMN juvenil INTEGER NOT NULL DEFAULT 0');
      } catch (_) {}
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    // 1. Jugadores
    await db.execute('''
      CREATE TABLE jugadores (
        id $idType,
        nombre $textType,
        apellido $textType,
        numero $integerType,
        posicion_principal $textType,
        posicion_secundaria $textType,
        foto $textType,
        estado $textType,
        telefono TEXT NOT NULL DEFAULT "",
        juvenil INTEGER NOT NULL DEFAULT 0,
        goles $integerType DEFAULT 0,
        asistencias $integerType DEFAULT 0,
        amarillas $integerType DEFAULT 0,
        rojas $integerType DEFAULT 0,
        jugados $integerType DEFAULT 0,
        ausentes $integerType DEFAULT 0
      )
    ''');

    // 2. Partidos
    await db.execute('''
      CREATE TABLE partidos (
        id $idType,
        fecha $textType,
        hora $textType,
        rival $textType,
        lugar $textType,
        torneo $textType,
        goles_favor $integerType DEFAULT 0,
        goles_contra $integerType DEFAULT 0,
        finalizado $integerType DEFAULT 0
      )
    ''');

    // 3. Asistencias
    await db.execute('''
      CREATE TABLE asistencias (
        partido_id $integerType,
        jugador_id $integerType,
        asistio $integerType,
        PRIMARY KEY (partido_id, jugador_id)
      )
    ''');

    // 4. Estadísticas de Jugadores en Partidos
    await db.execute('''
      CREATE TABLE partido_estadisticas (
        id $idType,
        partido_id $integerType,
        jugador_id $integerType,
        goles $integerType DEFAULT 0,
        asistencias $integerType DEFAULT 0,
        amarillas $integerType DEFAULT 0,
        rojas $integerType DEFAULT 0
      )
    ''');

    // 5. Alineaciones
    await db.execute('''
      CREATE TABLE alineaciones (
        id $idType,
        nombre $textType,
        fecha $textType,
        formacion $textType
      )
    ''');

    // 6. Posiciones en Alineaciones
    await db.execute('''
      CREATE TABLE posiciones_alineacion (
        id $idType,
        alineacion_id $integerType,
        jugador_id $integerType,
        x $realType,
        y $realType
      )
    ''');

    // 7. Campeonatos
    await db.execute('''
      CREATE TABLE campeonatos (
        id $idType,
        nombre $textType,
        fecha_inicio $textType,
        fecha_fin $textType,
        descripcion $textType
      )
    ''');

    // No seed data - the app starts empty
  }

  // --- OPERACIONES JUGADORES ---
  Future<int> insertJugador(Jugador jugador) async {
    if (_useInMemoryFallback) {
      final id = _memJugadores.isEmpty ? 1 : (_memJugadores.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final newMap = jugador.toMap();
      newMap['id'] = id;
      _memJugadores.add(newMap);
      return id;
    }

    final db = await database;
    if (db == null) return 0;
    return await db.insert('jugadores', jugador.toMap());
  }

  Future<List<Jugador>> getJugadores() async {
    if (_useInMemoryFallback) {
      return _memJugadores.map((m) => Jugador.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('jugadores', orderBy: 'nombre ASC');
    return maps.map((m) => Jugador.fromMap(m)).toList();
  }

  Future<int> updateJugador(Jugador jugador) async {
    if (_useInMemoryFallback) {
      final index = _memJugadores.indexWhere((e) => e['id'] == jugador.id);
      if (index != -1) {
        _memJugadores[index] = jugador.toMap();
        return 1;
      }
      return 0;
    }

    final db = await database;
    if (db == null) return 0;
    return await db.update(
      'jugadores',
      jugador.toMap(),
      where: 'id = ?',
      whereArgs: [jugador.id],
    );
  }

  Future<int> deleteJugador(int id) async {
    if (_useInMemoryFallback) {
      _memJugadores.removeWhere((e) => e['id'] == id);
      _memPosicionesAlineacion.removeWhere((e) => e['jugador_id'] == id);
      _memPartidoEstadisticas.removeWhere((e) => e['jugador_id'] == id);
      _memAsistencias.removeWhere((e) => e['jugador_id'] == id);
      return 1;
    }

    final db = await database;
    if (db == null) return 0;
    await db.delete('posiciones_alineacion', where: 'jugador_id = ?', whereArgs: [id]);
    await db.delete('partido_estadisticas', where: 'jugador_id = ?', whereArgs: [id]);
    await db.delete('asistencias', where: 'jugador_id = ?', whereArgs: [id]);
    return await db.delete('jugadores', where: 'id = ?', whereArgs: [id]);
  }

  // --- OPERACIONES PARTIDOS ---
  Future<int> insertPartido(Partido partido) async {
    if (_useInMemoryFallback) {
      final id = _memPartidos.isEmpty ? 1 : (_memPartidos.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final newMap = partido.toMap();
      newMap['id'] = id;
      _memPartidos.add(newMap);
      return id;
    }

    final db = await database;
    if (db == null) return 0;
    return await db.insert('partidos', partido.toMap());
  }

  Future<List<Partido>> getPartidos() async {
    if (_useInMemoryFallback) {
      return _memPartidos.map((m) => Partido.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('partidos', orderBy: 'fecha DESC, hora DESC');
    return maps.map((m) => Partido.fromMap(m)).toList();
  }

  Future<int> updatePartido(Partido partido) async {
    if (_useInMemoryFallback) {
      final index = _memPartidos.indexWhere((e) => e['id'] == partido.id);
      if (index != -1) {
        _memPartidos[index] = partido.toMap();
        return 1;
      }
      return 0;
    }

    final db = await database;
    if (db == null) return 0;
    return await db.update(
      'partidos',
      partido.toMap(),
      where: 'id = ?',
      whereArgs: [partido.id],
    );
  }

  // --- ASISTENCIAS Y ESTADISTICAS DE PARTIDOS ---
  Future<void> registrarAsistencias(int partidoId, List<AsistenciaPartido> asistenciasList) async {
    if (_useInMemoryFallback) {
      _memAsistencias.removeWhere((e) => e['partido_id'] == partidoId);
      for (var a in asistenciasList) {
        _memAsistencias.add(a.toMap());
      }
      return;
    }

    final db = await database;
    if (db == null) return;

    final batch = db.batch();
    batch.delete('asistencias', where: 'partido_id = ?', whereArgs: [partidoId]);
    for (var a in asistenciasList) {
      batch.insert('asistencias', a.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<AsistenciaPartido>> getAsistencias(int partidoId) async {
    if (_useInMemoryFallback) {
      final matches = _memAsistencias.where((e) => e['partido_id'] == partidoId);
      return matches.map((m) => AsistenciaPartido.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('asistencias', where: 'partido_id = ?', whereArgs: [partidoId]);
    return maps.map((m) => AsistenciaPartido.fromMap(m)).toList();
  }

  Future<void> registrarEstadisticasPartido(int partidoId, List<EstadisticaJugadorPartido> statsList) async {
    if (_useInMemoryFallback) {
      _memPartidoEstadisticas.removeWhere((e) => e['partido_id'] == partidoId);
      for (var s in statsList) {
        final id = _memPartidoEstadisticas.isEmpty ? 1 : (_memPartidoEstadisticas.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
        final map = s.toMap();
        map['id'] = id;
        _memPartidoEstadisticas.add(map);
      }
      return;
    }

    final db = await database;
    if (db == null) return;

    final batch = db.batch();
    batch.delete('partido_estadisticas', where: 'partido_id = ?', whereArgs: [partidoId]);
    for (var s in statsList) {
      batch.insert('partido_estadisticas', s.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<EstadisticaJugadorPartido>> getEstadisticasPartido(int partidoId) async {
    if (_useInMemoryFallback) {
      final matches = _memPartidoEstadisticas.where((e) => e['partido_id'] == partidoId);
      return matches.map((m) => EstadisticaJugadorPartido.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('partido_estadisticas', where: 'partido_id = ?', whereArgs: [partidoId]);
    return maps.map((m) => EstadisticaJugadorPartido.fromMap(m)).toList();
  }

  // --- RECALCULAR ESTADISTICAS HISTORICAS ---
  Future<void> consolidarEstadisticasJugadores() async {
    // Obtenemos los jugadores
    final jugadoresList = await getJugadores();
    
    // Obtenemos todos los partidos finalizados
    final partidosList = await getPartidos();
    final finalizadosIds = partidosList.where((p) => p.finalizado).map((p) => p.id!).toList();

    for (var jugador in jugadoresList) {
      int totalGoles = 0;
      int totalAsistencias = 0;
      int totalAmarillas = 0;
      int totalRojas = 0;
      int totalJugados = 0;
      int totalAusentes = 0;

      for (var pId in finalizadosIds) {
        // Asistencia
        bool asistio = false;
        if (_useInMemoryFallback) {
          final match = _memAsistencias.where((e) => e['partido_id'] == pId && e['jugador_id'] == jugador.id);
          if (match.isNotEmpty) {
            asistio = match.first['asistio'] == 1;
          }
        } else {
          final db = await database;
          final maps = await db!.query('asistencias', 
            where: 'partido_id = ? AND jugador_id = ?', 
            whereArgs: [pId, jugador.id]
          );
          if (maps.isNotEmpty) {
            asistio = maps.first['asistio'] == 1;
          }
        }

        if (asistio) {
          totalJugados++;
          
          // Estadísticas en ese partido
          int golesPart = 0;
          int asistPart = 0;
          int amarillasPart = 0;
          int rojasPart = 0;

          if (_useInMemoryFallback) {
            final matches = _memPartidoEstadisticas.where((e) => e['partido_id'] == pId && e['jugador_id'] == jugador.id);
            if (matches.isNotEmpty) {
              golesPart = matches.first['goles'] ?? 0;
              asistPart = matches.first['asistencias'] ?? 0;
              amarillasPart = matches.first['amarillas'] ?? 0;
              rojasPart = matches.first['rojas'] ?? 0;
            }
          } else {
            final db = await database;
            final maps = await db!.query('partido_estadisticas', 
              where: 'partido_id = ? AND jugador_id = ?', 
              whereArgs: [pId, jugador.id]
            );
            if (maps.isNotEmpty) {
              golesPart = (maps.first['goles'] as int?) ?? 0;
              asistPart = (maps.first['asistencias'] as int?) ?? 0;
              amarillasPart = (maps.first['amarillas'] as int?) ?? 0;
              rojasPart = (maps.first['rojas'] as int?) ?? 0;
            }
          }

          totalGoles += golesPart;
          totalAsistencias += asistPart;
          totalAmarillas += amarillasPart;
          totalRojas += rojasPart;
        } else {
          // Si no asistió pero el partido está finalizado, cuenta como ausente
          totalAusentes++;
        }
      }

      // Actualizar jugador
      final updatedJugador = jugador.copyWith(
        goles: totalGoles,
        asistencias: totalAsistencias,
        amarillas: totalAmarillas,
        rojas: totalRojas,
        jugados: totalJugados,
        ausentes: totalAusentes,
      );
      await updateJugador(updatedJugador);
    }
  }

  // --- OPERACIONES ALINEACIONES ---
  Future<int> insertAlineacion(Alineacion alineacion, List<PosicionAlineacion> posiciones) async {
    if (_useInMemoryFallback) {
      final aId = _memAlineaciones.isEmpty ? 1 : (_memAlineaciones.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final newA = alineacion.toMap();
      newA['id'] = aId;
      _memAlineaciones.add(newA);

      for (var p in posiciones) {
        final pId = _memPosicionesAlineacion.isEmpty ? 1 : (_memPosicionesAlineacion.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
        final map = p.toMap();
        map['id'] = pId;
        map['alineacion_id'] = aId;
        _memPosicionesAlineacion.add(map);
      }
      return aId;
    }

    final db = await database;
    if (db == null) return 0;

    return await db.transaction((txn) async {
      final alineacionId = await txn.insert('alineaciones', alineacion.toMap());
      for (var p in posiciones) {
        await txn.insert('posiciones_alineacion', {
          'alineacion_id': alineacionId,
          'jugador_id': p.jugadorId,
          'x': p.x,
          'y': p.y,
        });
      }
      return alineacionId;
    });
  }

  Future<List<Alineacion>> getAlineaciones() async {
    if (_useInMemoryFallback) {
      return _memAlineaciones.map((m) => Alineacion.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('alineaciones', orderBy: 'fecha DESC, id DESC');
    return maps.map((m) => Alineacion.fromMap(m)).toList();
  }

  Future<List<PosicionAlineacion>> getPosicionesAlineacion(int alineacionId) async {
    if (_useInMemoryFallback) {
      final matches = _memPosicionesAlineacion.where((e) => e['alineacion_id'] == alineacionId);
      return matches.map((m) => PosicionAlineacion.fromMap(m)).toList();
    }

    final db = await database;
    if (db == null) return [];
    final maps = await db.query('posiciones_alineacion', where: 'alineacion_id = ?', whereArgs: [alineacionId]);
    return maps.map((m) => PosicionAlineacion.fromMap(m)).toList();
  }

  Future<int> deleteAlineacion(int id) async {
    if (_useInMemoryFallback) {
      _memAlineaciones.removeWhere((e) => e['id'] == id);
      _memPosicionesAlineacion.removeWhere((e) => e['alineacion_id'] == id);
      return 1;
    }

    final db = await database;
    if (db == null) return 0;
    await db.delete('posiciones_alineacion', where: 'alineacion_id = ?', whereArgs: [id]);
    return await db.delete('alineaciones', where: 'id = ?', whereArgs: [id]);
  }

  // --- OPERACIONES CAMPEONATOS ---
  Future<int> insertCampeonato(Campeonato campeonato) async {
    if (_useInMemoryFallback) {
      final id = _memCampeonatos.isEmpty ? 1 : (_memCampeonatos.map((e) => e['id'] as int).reduce((a, b) => a > b ? a : b) + 1);
      final newMap = campeonato.toMap();
      newMap['id'] = id;
      _memCampeonatos.add(newMap);
      return id;
    }
    final db = await database;
    if (db == null) return 0;
    return await db.insert('campeonatos', campeonato.toMap());
  }

  Future<List<Campeonato>> getCampeonatos() async {
    if (_useInMemoryFallback) {
      return _memCampeonatos.map((m) => Campeonato.fromMap(m)).toList();
    }
    final db = await database;
    if (db == null) return [];
    final maps = await db.query('campeonatos', orderBy: 'id DESC');
    return maps.map((m) => Campeonato.fromMap(m)).toList();
  }

  Future<int> updateCampeonato(Campeonato campeonato) async {
    if (_useInMemoryFallback) {
      final index = _memCampeonatos.indexWhere((e) => e['id'] == campeonato.id);
      if (index != -1) { _memCampeonatos[index] = campeonato.toMap(); return 1; }
      return 0;
    }
    final db = await database;
    if (db == null) return 0;
    return await db.update('campeonatos', campeonato.toMap(), where: 'id = ?', whereArgs: [campeonato.id]);
  }

  Future<int> deleteCampeonato(int id) async {
    if (_useInMemoryFallback) {
      _memCampeonatos.removeWhere((e) => e['id'] == id);
      return 1;
    }
    final db = await database;
    if (db == null) return 0;
    return await db.delete('campeonatos', where: 'id = ?', whereArgs: [id]);
  }
}
