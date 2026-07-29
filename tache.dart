import 'tache_base.dart';

/// Classe abstraite Tache
abstract class Tache extends TacheBase {
  Tache({
    required super.id,
    required super.titre,
    required super.priorite,
    super.dateLimite,
    super.estCompletee = false,
    DateTime? super.dateCreation,
  });

  @override
  String get typeTache => 'standard';

  @override
  Map<String, dynamic> versJson() {
    return {
      'id': id,
      'titre': titre,
      'priorite': priorite.valeur,
      'dateLimite': dateLimite?.toIso8601String(),
      'estCompletee': estCompletee,
      'dateCreation': dateCreation.toIso8601String(),
      'type': 'standard',
    };
  }
}