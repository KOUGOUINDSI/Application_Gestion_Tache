import 'tache.dart';
import 'tache_standard.dart';
import 'tache_urgente.dart';

class TacheFactory {
  static Tache depuisJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    if (type == 'urgente') {
      return TacheUrgente.depuisJson(json);
    }
    return TacheStandard.depuisJson(json);
  }
}