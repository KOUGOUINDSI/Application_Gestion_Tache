# 📋 Gestionnaire de Tâches - CLI

Application de gestion de tâches en ligne de commande développée en Dart.

## 🚀 Fonctionnalités

- ✅ Ajouter des tâches avec titre, priorité et date limite
- ✅ Gestion des tâches urgentes avec validation
- ✅ Tri des tâches par priorité ou date
- ✅ Marquage des tâches comme terminées
- ✅ Suppression des tâches
- ✅ Statistiques détaillées
- ✅ Persistance des données en JSON
- ✅ Plus de 15 tests unitaires


## 📂 Architecture

Application_Gestion_Tache/
├── lib/
│   ├── exceptions/
│   │   └── exceptions_tache.dart
│   ├── models/
│   │   ├── tache_base.dart         (interface ITache + enum Priorite + classe abstraite TacheBase)
│   │   ├── tache.dart              (classe abstraite Tache)
│   │   ├── tache_standard.dart     (classe concrète TacheStandard)
│   │   ├── tache_urgente.dart      (classe concrète TacheUrgente)
│   │   └── tache_factory.dart      (factory pour désérialisation)
│   ├── repositories/
│   │   ├── repository_interface.dart  (interface générique IRepository<T>)
│   │   └── repertoire_taches.dart     (implémentation JSON)
│   ├── services/
│   │   └── service_taches.dart
│   └── task_manager_cli.dart
├── test/
│   └── tache_test.dart
├── .github/workflows/
│   └── ci.yml
├── pubspec.yaml
├── analysis_options.yaml
└── README.md

## 🎮 Utilisation

Lancer l'application :
dart run lib/main.dart

## Commandes disponibles
# Ajouter une tâche simple
ajouter "Acheter du pain" moyenne 2026-08-01

# Ajouter une tâche urgente
ajouter "Corriger bug critique" élevée 2026-07-28 --urgente --raison "Production bloquée"

# Lister les tâches (triées par priorité par défaut)
lister

# Lister triées par date
lister --trier date

# Marquer une tâche comme terminée
terminer abc12345

# Supprimer une tâche
supprimer abc12345

# Voir les statistiques
stats

# Supprimer toutes les tâches
effacer

# Aide
aide

# Quitter
quitter


## 📋 Prérequis

- Dart SDK >= 3.0.0
- Git

## 🛠️ Installation

```bash
# Cloner le dépôt
git clone https://github.com/KOUGOUINDSI/Application_Gestion_Tache.git
cd Application_Gestion_Tache

# Installer les dépendances
dart pub get