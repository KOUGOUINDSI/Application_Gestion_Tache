import 'dart:convert';
import 'dart:io';

import '../exceptions/exceptions_tache.dart';
import '../models/tache.dart';
import '../models/tache_factory.dart';
import 'repository_interface.dart';

class RepertoireTaches implements IRepository<Tache> {
  final String _cheminStockage;
  List<Tache> _taches = [];

  RepertoireTaches({String? cheminStockage})
      : _cheminStockage = cheminStockage ?? 'taches.json';

  @override
  Future<List<Tache>> toutRecuperer() async {
    await _chargerDepuisFichier();
    return List<Tache>.from(_taches);
  }

  @override
  Future<Tache?> recupererParId(String id) async {
    await _chargerDepuisFichier();
    try {
      return _taches.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> ajouter(Tache tache) async {
    await _chargerDepuisFichier();
    _taches.add(tache);
    await _sauvegarderDansFichier();
  }

  @override
  Future<void> mettreAJour(Tache tache) async {
    await _chargerDepuisFichier();
    final index = _taches.indexWhere((t) => t.id == tache.id);
    if (index == -1) throw TacheNonTrouveeException(tache.id);
    _taches[index] = tache;
    await _sauvegarderDansFichier();
  }

  @override
  Future<void> supprimer(String id) async {
    await _chargerDepuisFichier();
    final index = _taches.indexWhere((t) => t.id == id);
    if (index == -1) throw TacheNonTrouveeException(id);
    _taches.removeAt(index);
    await _sauvegarderDansFichier();
  }

  Future<void> _chargerDepuisFichier() async {
    try {
      final fichier = File(_cheminStockage);
      if (!await fichier.exists()) {
        _taches = [];
        return;
      }
      final contenu = await fichier.readAsString();
      if (contenu.trim().isEmpty) {
        _taches = [];
        return;
      }
      final List<dynamic> donneesJson = json.decode(contenu);
      _taches = donneesJson
          .map((json) => TacheFactory.depuisJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ErreurStockageException('Impossible de charger les tâches : $e');
    }
  }

  Future<void> _sauvegarderDansFichier() async {
    try {
      final fichier = File(_cheminStockage);
      final donneesJson = json.encode(_taches.map((t) => t.versJson()).toList());
      await fichier.writeAsString(donneesJson, flush: true);
    } catch (e) {
      throw ErreurStockageException('Impossible de sauvegarder les tâches : $e');
    }
  }

  String get cheminStockage => _cheminStockage;
}