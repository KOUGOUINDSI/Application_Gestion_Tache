/// =================== Gestion des erreurs personnalisées =============
/// Classe de base pour toutes les exceptions de l'application
abstract class ExceptionTache implements Exception {
  final String message;

  ExceptionTache(this.message);

  @override
  String toString() {
    return '$message';
  }
}

/// Exception levée quand une tâche n'est pas trouvée
class TacheNonTrouveeException extends ExceptionTache {
  TacheNonTrouveeException(String id)
      : super('La tâche avec l\'ID "$id" n\'existe pas');
}

/// Exception levée quand la priorité est invalide
class PrioriteInvalideException extends ExceptionTache {
  PrioriteInvalideException(String priorite)
      : super(
            'Priorité invalide : "$priorite". Utilisez "faible", "moyenne" ou "élevée"');
}

/// Exception levée quand le format de date est invalide
class FormatDateInvalideException extends ExceptionTache {
  FormatDateInvalideException(String date)
      : super(
            'Format de date invalide : "$date". Utilisez AAAA-MM-JJ (ex: 2026-07-26)');
}

/// Exception levée quand une opération de stockage échoue
class ErreurStockageException extends ExceptionTache {
  ErreurStockageException(String message)
      : super('Erreur de stockage : $message');
}

/// Exception levée quand une validation échoue
class ErreurValidationException extends ExceptionTache {
  ErreurValidationException(String message)
      : super('Erreur de validation : $message');
}
