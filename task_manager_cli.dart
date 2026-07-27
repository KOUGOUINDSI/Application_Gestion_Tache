import 'dart:io';
import 'exceptions/exceptions_tache.dart';
import 'models/tache.dart';
import 'repositories/repertoire_taches.dart';
import 'services/service_taches.dart';

/// Point d'entrée de l'application CLI
void main() async {
  final repertoire = RepertoireTaches();
  final service = ServiceTaches(repertoire);

  print('\nGestionnaire de Tâches - CLI');
  print('=' * 60);
  print('Commandes disponibles :');
  print('  ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
  print('    priorite : faible, moyenne, élevée');
  print('    dateLimite : AAAA-MM-JJ (optionnel)');
  print('  lister [--trier: priorite|date]');
  print('  terminer <id>');
  print('  supprimer <id>');
  print('  stats');
  print('  effacer');
  print('  aide');
  print('  quitter');
  print('=' * 60);

  while (true) {
    stdout.write('\n> ');
    final saisie = stdin.readLineSync()?.trim();

    if (saisie == null || saisie.isEmpty) {
      continue;
    }

    if (saisie.toLowerCase() == 'quitter') {
      print('Au revoir !');
      break;
    }

    try {
      await traiterCommande(saisie, service);
    } on ExceptionTache catch (e) {
      print(e);
    } catch (e) {
      print('Erreur inattendue : $e');
    }
  }
}

/// Traitement des commandes
Future<void> traiterCommande(String saisie, ServiceTaches service) async {
  final parties = saisie.split(' ');
  if (parties.isEmpty) return;

  final commande = parties[0].toLowerCase();

  switch (commande) {
    case 'ajouter':
      await gererAjout(parties, service);
      break;
    case 'lister':
      await gererListe(parties, service);
      break;
    case 'terminer':
      await gererTerminer(parties, service);
      break;
    case 'supprimer':
      await gererSupprimer(parties, service);
      break;
    case 'stats':
      await gererStats(service);
      break;
    case 'effacer':
      await gererEffacer(service);
      break;
    case 'aide':
      afficherAide();
      break;
    default:
      print('Commande inconnue : "$commande". Tapez "aide" pour voir les commandes disponibles.');
  }
}

/// Gestion de la commande "ajouter"
Future<void> gererAjout(List<String> parties, ServiceTaches service) async {
  if (parties.length < 3) {
    print('Utilisation : ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
    return;
  }

  final titre = parties[1];
  final priorite = parties[2];
  String? dateLimite;
  bool estUrgente = false;
  String? raisonUrgence;

  int i = 3;
  while (i < parties.length) {
    final arg = parties[i];
    if (arg == '--urgente') {
      estUrgente = true;
    } else if (arg == '--raison' && i + 1 < parties.length) {
      raisonUrgence = parties[i + 1];
      i++;
    } else if (!arg.startsWith('--')) {
      dateLimite = arg;
    }
    i++;
  }

  await service.ajouterTache(
    titre: titre,
    prioriteStr: priorite,
    dateLimiteStr: dateLimite,
    estUrgente: estUrgente,
    raisonUrgence: raisonUrgence,
  );

  print('Tâche ajoutée avec succès !');
}

/// Gestion de la commande "lister"
Future<void> gererListe(List<String> parties, ServiceTaches service) async {
  String trierPar = 'priorite';

  if (parties.length >= 3 && parties[1] == '--trier') {
    trierPar = parties[2].toLowerCase();
    if (trierPar != 'priorite' && trierPar != 'date') {
      print('Option de tri invalide. Utilisez "priorite" ou "date".');
      return;
    }
  }

  List<Tache> taches;
  if (trierPar == 'date') {
    taches = await service.trierParDateLimite();
  } else {
    taches = await service.trierParPriorite();
  }

  if (taches.isEmpty) {
    print('Aucune tâche trouvée.');
    return;
  }

  print('\n Liste des tâches (triées par $trierPar) :');
  print('-' * 60);
  for (var tache in taches) {
    print(tache);
  }
  print('-' * 60);
  print('Total : ${taches.length} tâches');
}

/// Gestion de la commande "terminer"
Future<void> gererTerminer(List<String> parties, ServiceTaches service) async {
  if (parties.length < 2) {
    print('Utilisation : terminer <id>');
    return;
  }

  final id = parties[1];
  await service.marquerCompletee(id);
  print('Tâche "$id" marquée comme terminée !');
}

/// Gestion de la commande "supprimer"
Future<void> gererSupprimer(List<String> parties, ServiceTaches service) async {
  if (parties.length < 2) {
    print('Utilisation : supprimer <id>');
    return;
  }

  final id = parties[1];
  await service.supprimerTache(id);
  print('Tâche "$id" supprimée avec succès !');
}

/// Gestion de la commande "stats"
Future<void> gererStats(ServiceTaches service) async {
  final stats = await service.obtenirStatistiques();

  print('\n Statistiques des tâches :');
  print('=' * 40);
  print('Total des tâches   : ${stats['total']}');
  print('Tâches terminées   : ${stats['completees']} ✓');
  print('Tâches en attente  : ${stats['enAttente']} ○');
  print('Tâches urgentes    : ${stats['urgentes']}');
  print('\nPar priorité :');
  print('  Élevée   : ${stats['parPriorite']['elevee']}');
  print('  Moyenne  : ${stats['parPriorite']['moyenne']}');
  print('  Faible   : ${stats['parPriorite']['faible']}');
  print('=' * 40);
}

/// Gestion de la commande "effacer"
Future<void> gererEffacer(ServiceTaches service) async {
  final taches = await service.toutRecuperer();
  if (taches.isEmpty) {
    print('Aucune tâche à effacer.');
    return;
  }

  print('Êtes-vous sûr de vouloir supprimer toutes les tâches ? (o/n)');
  final confirmation = stdin.readLineSync()?.toLowerCase();
  if (confirmation == 'o' || confirmation == 'oui') {
    for (var tache in taches) {
      await service.supprimerTache(tache.id);
    }
    print('Toutes les tâches ont été supprimées !');
  } else {
    print('Opération annulée.');
  }
}

/// Affichage de l'aide
void afficherAide() {
  print('\n Commandes disponibles :');
  print('=' * 60);
  print('  ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
  print('    Ajoute une nouvelle tâche');
  print('    priorite : faible, moyenne, élevée');
  print('    dateLimite : AAAA-MM-JJ (optionnel)');
  print('    --urgente : Marque la tâche comme urgente');
  print('    --raison : Raison de l\'urgence (obligatoire si --urgente)');
  print('  lister [--trier: priorite|date]');
  print('    Liste toutes les tâches');
  print('  terminer <id>');
  print('    Marque une tâche comme terminée');
  print('  supprimer <id>');
  print('    Supprime une tâche');
  print('  stats');
  print('    Affiche les statistiques des tâches');
  print('  effacer');
  print('    Supprime toutes les tâches (demande confirmation)');
  print('  aide');
  print('    Affiche ce message d\'aide');
  print('  quitter');
  print('    Quitte l\'application');
}