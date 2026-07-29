import 'tache.dart';
import 'tache_base.dart';
// Priorite est accessible via TacheBase (hérité)

class TacheStandard extends Tache {
  TacheStandard({
    required super.id,
    required super.titre,
    required super.priorite,
    super.dateLimite,
    super.estCompletee = false,
    DateTime? super.dateCreation,
  });

  factory TacheStandard.depuisJson(Map<String, dynamic> json) {
    return TacheStandard(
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
    );
  }
}