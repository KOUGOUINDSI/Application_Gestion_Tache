import '../exceptions/exceptions_tache.dart';

/// Interface définissant le contrat d'une tâche
abstract class ITache {
  String get id;
  String get titre;
  Priorite get priorite;
  DateTime? get dateLimite;
  bool get estCompletee;
  DateTime get dateCreation;

  void marquerCompletee();
  Map<String, dynamic> versJson();
}

/// Énumération des niveaux de priorité (simplifiée sans `valeur` redondante)
enum Priorite {
  faible,
  moyenne,
  elevee;

  /// Convertit une chaîne en Priorite
  static Priorite depuisString(String valeur) {
    return Priorite.values.firstWhere(
      (p) => p.name == valeur.toLowerCase(),
      orElse: () => throw PrioriteInvalideException(valeur),
    );
  }

  /// Retourne la liste des priorités disponibles
  static String listeFormatee() {
    return values.map((p) => p.name).join(', ');
  }
}

/// Classe de base abstraite pour toutes les tâches (implémente ITache)
abstract class Tache implements ITache {
  @override
  final String id;
  @override
  String titre;
  @override
  Priorite priorite;
  @override
  DateTime? dateLimite;
  @override
  bool estCompletee;
  @override
  final DateTime dateCreation;

  /// Constructeur principal
  Tache({
    required this.id,
    required this.titre,
    required this.priorite,
    this.dateLimite,
    this.estCompletee = false,
    DateTime? dateCreation,
  }) : dateCreation = dateCreation ?? DateTime.now();

  @override
  void marquerCompletee() {
    estCompletee = true;
  }

  @override
  Map<String, dynamic> versJson() {
    return {
      'id': id,
      'titre': titre,
      'priorite': priorite.name,
      'dateLimite': dateLimite?.toIso8601String(),
      'estCompletee': estCompletee,
      'dateCreation': dateCreation.toIso8601String(),
    };
  }

  /// Crée une tâche à partir d'un JSON (factory pour les classes filles)
  factory Tache.depuisJson(Map<String, dynamic> json) {
    // Note : Cette factory est redondante si on utilise TacheStandard, 
    // mais on la garde pour compatibilité avec le repository.
    return TacheStandard(
      id: json['id'],
      titre: json['titre'],
      priorite: Priorite.depuisString(json['priorite']),
      dateLimite: json['dateLimite'] != null
          ? DateTime.parse(json['dateLimite'])
          : null,
      estCompletee: json['estCompletee'] ?? false,
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : DateTime.now(),
    );
  }

  @override
  String toString() {
    final statut = estCompletee ? '✓' : '○';
    final dateStr =
        dateLimite != null ? ' | Échéance : ${_formaterDate(dateLimite!)}' : '';
    final prioriteStr = priorite.name.toUpperCase().padRight(8);
    return '$statut [$prioriteStr] $titre$dateStr';
  }

  String _formaterDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

/// Classe concrète pour une tâche standard (non urgente)
class TacheStandard extends Tache {
  TacheStandard({
    required super.id,
    required super.titre,
    required super.priorite,
    super.dateLimite,
    super.estCompletee = false,
    DateTime? super.dateCreation,
  });

  // Méthode pour recréer depuis JSON spécifique aux tâches standards
  static TacheStandard depuisJson(Map<String, dynamic> json) {
    return TacheStandard(
      id: json['id'],
      titre: json['titre'],
      priorite: Priorite.depuisString(json['priorite']),
      dateLimite: json['dateLimite'] != null
          ? DateTime.parse(json['dateLimite'])
          : null,
      estCompletee: json['estCompletee'] ?? false,
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : DateTime.now(),
    );
  }
}