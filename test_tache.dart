import 'dart:io';

import 'package:application_gestion_tache/exceptions/exceptions_tache.dart';
import 'package:application_gestion_tache/models/tache_base.dart';
import 'package:application_gestion_tache/models/tache_standard.dart';
import 'package:application_gestion_tache/models/tache_factory.dart';
import 'package:application_gestion_tache/models/tache_urgente.dart';
import 'package:application_gestion_tache/repositories/repertoire_taches.dart';
import 'package:application_gestion_tache/services/service_taches.dart';
import 'package:test/test.dart';

void main() {
  // Tests du modèle Tache
  group('Tests du modèle Tache', () {
    test('Créer une tâche avec des données valides', () {
      // CORRECTION : utiliser TacheStandard au lieu de Tache (classe abstraite)
      final tache = TacheStandard(
        id: 'test123',
        titre: 'Tâche de test',
        priorite: Priorite.moyenne,
        dateLimite: DateTime(2026, 7, 30),
      );

      expect(tache.id, 'test123');
      expect(tache.titre, 'Tâche de test');
      expect(tache.priorite, Priorite.moyenne);
      expect(tache.estCompletee, false);
      expect(tache.dateLimite, DateTime(2026, 7, 30));
      expect(tache.dateCreation, isNotNull);
    });

    test('Marquer une tâche comme terminée', () {
      // CORRECTION : utiliser TacheStandard au lieu de Tache
      final tache = TacheStandard(
        id: 'test123',
        titre: 'Tâche de test',
        priorite: Priorite.faible,
      );

      expect(tache.estCompletee, false);
      tache.marquerCompletee();
      expect(tache.estCompletee, true);
    });

    test('Conversion Tache vers JSON et depuis JSON', () {
      // CORRECTION : utiliser TacheStandard
      final tacheOriginale = TacheStandard(
        id: 'test123',
        titre: 'Tâche de test',
        priorite: Priorite.elevee,
        dateLimite: DateTime(2026, 7, 30),
        dateCreation: DateTime(2026, 7, 20),
      );

      final json = tacheOriginale.versJson();
      // Utilisation de la factory définie dans la classe Tache
      final tacheReconstruite = TacheFactory.depuisJson(json);

      expect(tacheReconstruite.id, tacheOriginale.id);
      expect(tacheReconstruite.titre, tacheOriginale.titre);
      expect(tacheReconstruite.priorite, tacheOriginale.priorite);
    });

    test('Priorite depuisString - valeurs valides', () {
      expect(Priorite.depuisString('faible'), Priorite.faible);
      expect(Priorite.depuisString('moyenne'), Priorite.moyenne);
      expect(Priorite.depuisString('élevée'), Priorite.elevee);
    });

    test('Priorite depuisString - valeur invalide lève une exception', () {
      expect(
        () => Priorite.depuisString('invalide'),
        throwsA(isA<PrioriteInvalideException>()),
      );
    });
  });

  // Tests du modèle TacheUrgente
  group('Tests du modèle TacheUrgente', () {
    test('Créer une tâche urgente avec des données valides', () {
      final tache = TacheUrgente(
        id: 'urgent123',
        titre: 'Tâche urgente',
        dateLimite: DateTime(2026, 7, 26),
        raisonUrgence: 'Bug critique en production',
      );

      expect(tache.priorite, Priorite.elevee);
      expect(tache.raisonUrgence, 'Bug critique en production');
      expect(tache.estCompletee, false);
    });

    test('Tâche urgente doit avoir une date limite', () {
      expect(
        () => TacheUrgente(
          id: 'urgent123',
          titre: 'Tâche urgente',
          dateLimite: null,
          raisonUrgence: 'Raison',
        ),
        throwsA(isA<ErreurValidationException>()),
      );
    });

    test('Tâche urgente doit avoir une priorité élevée', () {
      expect(
        () => TacheUrgente(
          id: 'urgent123',
          titre: 'Tâche urgente',
          priorite: Priorite.moyenne,
          dateLimite: DateTime(2026, 7, 26),
          raisonUrgence: 'Raison',
        ),
        throwsA(isA<ErreurValidationException>()),
      );
    });

    test('Tâche urgente doit avoir une raison', () {
      expect(
        () => TacheUrgente(
          id: 'urgent123',
          titre: 'Tâche urgente',
          dateLimite: DateTime(2026, 7, 26),
          raisonUrgence: '',
        ),
        throwsA(isA<ErreurValidationException>()),
      );
    });
  });

  // Tests du ServiceTaches
  group('Tests du ServiceTaches', () {
    late ServiceTaches service;
    late String cheminTest;

    setUp(() {
      cheminTest = 'test_taches_${DateTime.now().millisecondsSinceEpoch}.json';
      final repertoire = RepertoireTaches(cheminStockage: cheminTest);
      service = ServiceTaches(repertoire);
    });

    tearDown(() {
      try {
        final fichier = File(cheminTest);
        if (fichier.existsSync()) {
          fichier.deleteSync();
        }
      } catch (_) {}
    });

    test('Ajouter et récupérer une tâche', () async {
      await service.ajouterTache(
        titre: 'Tâche de test',
        prioriteStr: 'élevée',
        dateLimiteStr: '2026-07-30',
      );

      final taches = await service.toutRecuperer();
      expect(taches.length, 1);
      expect(taches[0].titre, 'Tâche de test');
    });

    test('Ajouter avec titre vide lève une exception', () async {
      expect(
        () => service.ajouterTache(
          titre: '',
          prioriteStr: 'moyenne',
        ),
        throwsA(isA<ErreurValidationException>()),
      );
    });

    test('Ajouter une tâche urgente avec données valides', () async {
      await service.ajouterTache(
        titre: 'Tâche urgente',
        prioriteStr: 'élevée',
        dateLimiteStr: '2026-07-26',
        estUrgente: true,
        raisonUrgence: 'Bug critique',
      );

      final taches = await service.toutRecuperer();
      expect(taches.length, 1);
      expect(taches[0] is TacheUrgente, true);
    });

    test('Marquer une tâche comme terminée', () async {
      await service.ajouterTache(
        titre: 'Tâche de test',
        prioriteStr: 'moyenne',
      );

      var taches = await service.toutRecuperer();
      final id = taches[0].id;

      expect(taches[0].estCompletee, false);
      await service.marquerCompletee(id);

      taches = await service.toutRecuperer();
      expect(taches[0].estCompletee, true);
    });

    test('Supprimer une tâche', () async {
      await service.ajouterTache(
        titre: 'Tâche à supprimer',
        prioriteStr: 'faible',
      );

      var taches = await service.toutRecuperer();
      expect(taches.length, 1);

      await service.supprimerTache(taches[0].id);
      taches = await service.toutRecuperer();
      expect(taches.length, 0);
    });

    test('Trier par priorité', () async {
      await service.ajouterTache(titre: 'Tâche faible', prioriteStr: 'faible');
      await service.ajouterTache(titre: 'Tâche élevée', prioriteStr: 'élevée');
      await service.ajouterTache(titre: 'Tâche moyenne', prioriteStr: 'moyenne');

      final triees = await service.trierParPriorite();
      
      // CORRECTION : remplacer .valeur par .name
      expect(triees[0].priorite.name, 'elevee');
      expect(triees[1].priorite.name, 'moyenne');
      expect(triees[2].priorite.name, 'faible');
    });
  });

  // Tests du Repository
  group('Tests du Repository', () {
    late RepertoireTaches repertoire;
    late String cheminTest;

    setUp(() {
      cheminTest = 'test_repo_${DateTime.now().millisecondsSinceEpoch}.json';
      repertoire = RepertoireTaches(cheminStockage: cheminTest);
    });

    tearDown(() {
      try {
        final fichier = File(cheminTest);
        if (fichier.existsSync()) {
          fichier.deleteSync();
        }
      } catch (_) {}
    });

    test('Ajouter et récupérer des tâches', () async {
      // CORRECTION : utiliser TacheStandard au lieu de Tache
      final tache = TacheStandard(
        id: 'test1',
        titre: 'Tâche de test',
        priorite: Priorite.moyenne,
      );

      await repertoire.ajouter(tache);
      final taches = await repertoire.toutRecuperer();
      
      expect(taches.length, 1);
      expect(taches[0].id, 'test1');
    });

    test('Récupérer une tâche par ID', () async {
      // CORRECTION : utiliser TacheStandard au lieu de Tache
      final tache = TacheStandard(
        id: 'test1',
        titre: 'Tâche de test',
        priorite: Priorite.moyenne,
      );

      await repertoire.ajouter(tache);
      final trouvee = await repertoire.recupererParId('test1');
      
      expect(trouvee, isNotNull);
      expect(trouvee!.id, 'test1');
    });

    test('Supprimer une tâche', () async {
      // CORRECTION : utiliser TacheStandard au lieu de Tache
      final tache = TacheStandard(
        id: 'test1',
        titre: 'Tâche de test',
        priorite: Priorite.moyenne,
      );

      await repertoire.ajouter(tache);
      await repertoire.supprimer('test1');
      
      final taches = await repertoire.toutRecuperer();
      expect(taches.length, 0);
    });
  });

  // Tests des exceptions
  group('Tests des exceptions', () {
    test('TacheNonTrouveeException a un message formaté', () {
      final exception = TacheNonTrouveeException('abc123');
      expect(exception.toString(), contains('abc123'));
    });

    test('PrioriteInvalideException a un message formaté', () {
      final exception = PrioriteInvalideException('extrême');
      expect(exception.toString(), contains('extrême'));
    });

    test('ErreurValidationException a un message formaté', () {
      final exception = ErreurValidationException('Données invalides');
      expect(exception.toString(), contains('Données invalides'));
    });
  });
}