import '../exceptions/exceptions_tache.dart';
import 'tache.dart';
import 'tache_base.dart';

class TacheUrgente extends Tache {
  final String raisonUrgence;

  TacheUrgente({
    required super.id,
    required super.titre,
    super.priorite = Priorite.elevee,
    required super.dateLimite,
    super.estCompletee = false,
    DateTime? super.dateCreation,
    required this.raisonUrgence,
  }) {
    if (super.priorite != Priorite.elevee) {
      throw ErreurValidationException('Les tâches urgentes doivent avoir une priorité "élevée"');
    }
    if (super.dateLimite == null) {
      throw ErreurValidationException('Les tâches urgentes doivent avoir une date limite');
    }
    if (raisonUrgence.trim().isEmpty) {
      throw ErreurValidationException('Les tâches urgentes doivent avoir une raison');
    }
  }

  @override
  String get typeTache => 'urgente';

  @override
  Map<String, dynamic> versJson() {
    final json = super.versJson();
    json['type'] = 'urgente';
    json['raisonUrgence'] = raisonUrgence;
    return json;
  }

  factory TacheUrgente.depuisJson(Map<String, dynamic> json) {
    return TacheUrgente(
      id: json['id'] as String,
      titre: json['titre'] as String,
      priorite: Priorite.depuisString(json['priorite'] as String),
      dateLimite: json['dateLimite'] != null
          ? DateTime.parse(json['dateLimite'] as String)
          : null,
      estCompletee: json['estCompletee'] as bool? ?? false,
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'] as String)
          : DateTime.now(),
      raisonUrgence: json['raisonUrgence'] as String? ?? 'Non spécifiée',
    );
  }

  @override
  String toString() {
    return '${super.toString()} | Raison : $raisonUrgence';
  }
}