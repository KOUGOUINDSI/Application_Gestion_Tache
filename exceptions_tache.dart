abstract class ExceptionTache implements Exception {
  final String message;
  ExceptionTache(this.message);

  @override
  String toString() => message;
}

class TacheNonTrouveeException extends ExceptionTache {
  TacheNonTrouveeException(String id) : super('La tâche avec l\'ID "$id" n\'existe pas');
}

class PrioriteInvalideException extends ExceptionTache {
  PrioriteInvalideException(String priorite)
      : super('Priorité invalide : "$priorite". Utilisez "faible", "moyenne" ou "élevée"');
}

class FormatDateInvalideException extends ExceptionTache {
  FormatDateInvalideException(String date)
      : super('Format de date invalide : "$date". Utilisez AAAA-MM-JJ');
}

class ErreurStockageException extends ExceptionTache {
  ErreurStockageException(String message) : super('Erreur de stockage : $message');
}

class ErreurValidationException extends ExceptionTache {
  ErreurValidationException(String message) : super('Erreur de validation : $message');
}