import 'dart:math';
import '../exceptions/exceptions_tache.dart';
import '../models/tache.dart';
import '../models/tache_urgente.dart';
import '../repositories/repertoire_taches.dart';

/// Service métier pour la gestion des tâches
class ServiceTaches {
  final RepertoireTaches repertoire;

  ServiceTaches(this.repertoire);

  /// Ajoute une nouvelle tâche avec validation
  Future<void> ajouterTache({
    required String titre,
    required String prioriteStr,
    String? dateLimiteStr,
    bool estUrgente = false,
    String? raisonUrgence,
  }) async {
    try {
      if (titre.trim().isEmpty) {
        throw ErreurValidationException(
            'Le titre de la tâche ne peut pas être vide');
      }

      final priorite = Priorite.depuisString(prioriteStr);

      DateTime? dateLimite;
      if (dateLimiteStr != null && dateLimiteStr.isNotEmpty) {
        try {
          dateLimite = DateTime.parse(dateLimiteStr.trim());

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          if (dateLimite.isBefore(today)) {
            throw ErreurValidationException(
                'La date limite ne peut pas être dans le passé');
          }
        } catch (e) {
          if (e is ErreurValidationException) {
            rethrow;
          }
          throw FormatDateInvalideException(dateLimiteStr);
        }
      }

      final id = _genererId();

      Tache tache;
      if (estUrgente) {
        if (raisonUrgence == null || raisonUrgence.trim().isEmpty) {
          throw ErreurValidationException(
              'Les tâches urgentes doivent avoir une raison');
        }
        tache = TacheUrgente(
          id: id,
          titre: titre.trim(),
          priorite: priorite,
          dateLimite: dateLimite,
          raisonUrgence: raisonUrgence.trim(),
        );
      } else {
        // Utilisation de la nouvelle classe concrète TacheStandard
        tache = TacheStandard(
          id: id,
          titre: titre.trim(),
          priorite: priorite,
          dateLimite: dateLimite,
        );
      }

      await repertoire.ajouter(tache);
    } catch (e) {
      rethrow;
    }
  }

  /// Récupère toutes les tâches
  Future<List<Tache>> toutRecuperer() {
    return repertoire.toutRecuperer();
  }

  /// Récupère les tâches triées par priorité
  Future<List<Tache>> trierParPriorite() async {
    final taches = await repertoire.toutRecuperer();
    final ordrePriorite = {'elevee': 0, 'moyenne': 1, 'faible': 2};

    taches.sort((a, b) {
      return ordrePriorite[a.priorite.name]!
          .compareTo(ordrePriorite[b.priorite.name]!);
    });

    return taches;
  }

  /// Récupère les tâches triées par date limite
  Future<List<Tache>> trierParDateLimite() async {
    final taches = await repertoire.toutRecuperer();

    taches.sort((a, b) {
      if (a.dateLimite == null && b.dateLimite == null) return 0;
      if (a.dateLimite == null) return 1;
      if (b.dateLimite == null) return -1;
      return a.dateLimite!.compareTo(b.dateLimite!);
    });

    return taches;
  }

  /// Marque une tâche comme terminée
  Future<void> marquerCompletee(String id) async {
    final tache = await repertoire.recupererParId(id);
    if (tache == null) {
      throw TacheNonTrouveeException(id);
    }
    if (tache.estCompletee) {
      throw ErreurValidationException('La tâche "$id" est déjà terminée');
    }
    tache.marquerCompletee();
    await repertoire.mettreAJour(tache);
  }

  /// Supprime une tâche
  Future<void> supprimerTache(String id) async {
    await repertoire.supprimer(id);
  }

  String _genererId() {
    const caracteres = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return List.generate(
        8, (index) => caracteres[random.nextInt(caracteres.length)]).join();
  }

  /// Récupère les statistiques des tâches
  Future<Map<String, dynamic>> obtenirStatistiques() async {
    final taches = await repertoire.toutRecuperer();
    final total = taches.length;
    final completees = taches.where((t) => t.estCompletee).length;
    final enAttente = total - completees;

    final parPriorite = {
      'faible': taches.where((t) => t.priorite == Priorite.faible).length,
      'moyenne': taches.where((t) => t.priorite == Priorite.moyenne).length,
      'elevee': taches.where((t) => t.priorite == Priorite.elevee).length,
    };

    final urgentes = taches.whereType<TacheUrgente>().length;

    return {
      'total': total,
      'completees': completees,
      'enAttente': enAttente,
      'parPriorite': parPriorite,
      'urgentes': urgentes,
    };
  }
}