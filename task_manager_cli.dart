import 'dart:io';
import 'exceptions/exceptions_tache.dart';
import 'models/tache.dart';
import 'repositories/repertoire_taches.dart';
import 'services/service_taches.dart';

void main() async {
  final repertoire = RepertoireTaches();
  final service = ServiceTaches(repertoire);

  print('\nGestionnaire de Tâches - CLI');
  print('=' * 60);
  print('Commandes disponibles :');
  print('  ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
  print('    priorite : faible, moyenne, élevée');
  print('    dateLimite : AAAA-MM-JJ (optionnel)');
  print('    Le titre peut être entre guillemets si il contient des espaces.');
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

    if (saisie == null || saisie.isEmpty) continue;

    if (saisie.toLowerCase() == 'quitter') {
      print('Au revoir !');
      break;
    }

    try {
      final parties = parseArgs(saisie);
      await traiterCommande(parties, service);
    } on ExceptionTache catch (e) {
      print(e);
    } catch (e) {
      print('Erreur inattendue : $e');
    }
  }
}

/// Découpe une ligne en arguments en respectant les guillemets doubles.
List<String> parseArgs(String ligne) {
  final args = <String>[];
  var courant = '';
  var dansGuillemets = false;

  for (var i = 0; i < ligne.length; i++) {
    final c = ligne[i];
    if (c == '"') {
      dansGuillemets = !dansGuillemets;
    } else if (c == ' ' && !dansGuillemets) {
      if (courant.isNotEmpty) {
        args.add(courant);
        courant = '';
      }
    } else {
      courant += c;
    }
  }
  if (courant.isNotEmpty) args.add(courant);

  return args;
}

Future<void> traiterCommande(List<String> parties, ServiceTaches service) async {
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

Future<void> gererAjout(List<String> args, ServiceTaches service) async {
  if (args.length < 3) {
    print('Utilisation : ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
    print('   Exemple : ajouter "Acheter du pain" moyenne 2026-07-30');
    return;
  }

  final titre = args[1];
  final priorite = args[2];
  String? dateLimite;
  bool estUrgente = false;
  String? raisonUrgence;

  int i = 3;
  while (i < args.length) {
    final arg = args[i];
    if (arg == '--urgente') {
      estUrgente = true;
    } else if (arg == '--raison' && i + 1 < args.length) {
      raisonUrgence = args[i + 1];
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

Future<void> gererListe(List<String> args, ServiceTaches service) async {
  String trierPar = 'priorite';

  if (args.length >= 3 && args[1] == '--trier') {
    trierPar = args[2].toLowerCase();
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

Future<void> gererTerminer(List<String> args, ServiceTaches service) async {
  if (args.length < 2) {
    print('Utilisation : terminer <id>');
    return;
  }

  final id = args[1];
  await service.marquerCompletee(id);
  print('Tâche "$id" marquée comme terminée !');
}

Future<void> gererSupprimer(List<String> args, ServiceTaches service) async {
  if (args.length < 2) {
    print('Utilisation : supprimer <id>');
    return;
  }

  final id = args[1];
  await service.supprimerTache(id);
  print('Tâche "$id" supprimée avec succès !');
}

Future<void> gererStats(ServiceTaches service) async {
  final stats = await service.obtenirStatistiques();

  print('\n Statistiques des tâches :');
  print('=' * 40);
  print('Total des tâches   : ${stats['total']}');
  print('Tâches terminées   : ${stats['completees']} ✓');
  print('Tâches en attente  : ${stats['enAttente']} ○');
  print('Tâches urgentes    : ${stats['urgentes']}');
  print('\nPar priorité :');
  print('  Élevée   : ${stats['parPriorite']['élevée']}');
  print('  Moyenne  : ${stats['parPriorite']['moyenne']}');
  print('  Faible   : ${stats['parPriorite']['faible']}');
  print('=' * 40);
}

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

void afficherAide() {
  print('\n Commandes disponibles :');
  print('=' * 60);
  print('  ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]');
  print('    Ajoute une nouvelle tâche');
  print('    priorite : faible, moyenne, élevée');
  print('    dateLimite : AAAA-MM-JJ (optionnel)');
  print('    --urgente : Marque la tâche comme urgente');
  print('    --raison : Raison de l\'urgence (obligatoire si --urgente)');
  print('    Le titre peut être entre guillemets (ex : "Mon titre avec espaces")');
  print('    Exemple : ajouter "Acheter du lait" moyenne');
  print('    Exemple : ajouter "Corriger bug" élevée 2026-07-26 --urgente --raison "Critique"');
  print('');
  print('  lister [--trier: priorite|date]');
  print('    Liste toutes les tâches');
  print('    Exemple : lister --trier date');
  print('');
  print('  terminer <id>');
  print('    Marque une tâche comme terminée');
  print('    Exemple : terminer abc123');
  print('');
  print('  supprimer <id>');
  print('    Supprime une tâche');
  print('    Exemple : supprimer abc123');
  print('');
  print('  stats');
  print('    Affiche les statistiques des tâches');
  print('');
  print('  effacer');
  print('    Supprime toutes les tâches (demande confirmation)');
  print('');
  print('  aide');
  print('    Affiche ce message d\'aide');
  print('');
  print('  quitter');
  print('    Quitte l\'application');
}