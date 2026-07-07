import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modele/redacteur.dart';

/// Gestionnaire de la base de donnees SQLite (singleton).
///
/// Encapsule l'ouverture de la base `redacteurs.db` et toutes les operations
/// CRUD sur la table `redacteurs`.
class DatabaseManager {
  // --- Singleton ---
  static final DatabaseManager _instance = DatabaseManager._interne();
  factory DatabaseManager() => _instance;
  DatabaseManager._interne();

  static const String _nomBase = 'redacteurs.db';
  static const String _table = 'redacteurs';

  Database? _base;

  /// Ouvre la base (et cree la table au besoin) si ce n'est pas deja fait,
  /// puis renvoie l'instance de [Database].
  Future<Database> initialisation() async {
    if (_base != null) return _base!;

    final cheminBase = join(await getDatabasesPath(), _nomBase);
    _base = await openDatabase(
      cheminBase,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            email TEXT NOT NULL
          )
        ''');
      },
    );
    return _base!;
  }

  /// Recupere tous les redacteurs, tries par nom.
  Future<List<Redacteur>> getAllRedacteurs() async {
    try {
      final db = await initialisation();
      final List<Map<String, dynamic>> lignes =
          await db.query(_table, orderBy: 'nom COLLATE NOCASE ASC');
      return lignes.map((ligne) => Redacteur.fromMap(ligne)).toList();
    } catch (e) {
      print('Erreur getAllRedacteurs: $e');
      return [];
    }
  }

  /// Insere un nouveau redacteur. L'id est laisse a null pour que SQLite
  /// gere l'auto-incrementation. Renvoie l'id genere.
  Future<int> insertRedacteur(Redacteur r) async {
    try {
      final db = await initialisation();
      final donnees = r.toMap()..remove('id');
      return await db.insert(_table, donnees);
    } catch (e) {
      print('Erreur insertRedacteur: $e');
      return -1;
    }
  }

  /// Met a jour un redacteur existant (identifie par son id).
  Future<int> updateRedacteur(Redacteur r) async {
    try {
      final db = await initialisation();
      return await db.update(
        _table,
        r.toMap(),
        where: 'id = ?',
        whereArgs: [r.id],
      );
    } catch (e) {
      print('Erreur updateRedacteur: $e');
      return -1;
    }
  }

  /// Supprime le redacteur correspondant a [id].
  Future<int> deleteRedacteur(int id) async {
    try {
      final db = await initialisation();
      return await db.delete(
        _table,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Erreur deleteRedacteur: $e');
      return -1;
    }
  }

  /// Supprime tous les redacteurs de la table (bonus "vider tout").
  Future<int> deleteAllRedacteurs() async {
    try {
      final db = await initialisation();
      return await db.delete(_table);
    } catch (e) {
      print('Erreur deleteAllRedacteurs: $e');
      return -1;
    }
  }
}
