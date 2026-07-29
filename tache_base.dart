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

/// Énumération des priorités
enum Priorite {
  faible('faible'),
  moyenne('moyenne'),
  elevee('élevée');

  final String valeur;
  const Priorite(this.valeur);

  /// Convertit une chaîne en Priorite (tolère les accents)
  static Priorite depuisString(String valeur) {
    // Normalisation : supprime les accents pour comparer
    final normalizedInput = valeur
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ù', 'u');
    
    return Priorite.values.firstWhere(
      (p) {
        final normalizedValue = p.valeur
            .toLowerCase()
            .replaceAll('é', 'e')
            .replaceAll('è', 'e');
        return normalizedValue == normalizedInput;
      },
      orElse: () => throw PrioriteInvalideException(valeur),
    );
  }

  static String listeFormatee() => values.map((p) => p.valeur).join(', ');
}

/// Classe abstraite de base pour toutes les tâches
abstract class TacheBase implements ITache {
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

  TacheBase({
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
  Map<String, dynamic> versJson();

  String get typeTache;

  String _formaterDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    final statut = estCompletee ? '✓' : '○';
    final dateStr = dateLimite != null ? ' | Échéance : ${_formaterDate(dateLimite!)}' : '';
    final prioriteStr = priorite.valeur.toUpperCase().padRight(8);
    final type = typeTache.isNotEmpty ? ' [$typeTache]' : '';
    return '$statut [$prioriteStr]$type $titre$dateStr';
  }
}