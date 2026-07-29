/// Interface générique pour le pattern Repository (déclarée formellement avec abstract)
abstract class IRepository<T> {
  Future<List<T>> toutRecuperer();
  Future<T?> recupererParId(String id);
  Future<void> ajouter(T item);
  Future<void> mettreAJour(T item);
  Future<void> supprimer(String id);
}