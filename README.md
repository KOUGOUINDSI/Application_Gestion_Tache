# 📋 Gestionnaire de Tâches - CLI

Application de gestion de tâches en ligne de commande développée en Dart pur.

## 🚀 Fonctionnalités

- ✅ Ajouter des tâches (titre, priorité, date limite optionnelle)
- ✅ Lister les tâches (triées par priorité ou par date)
- ✅ Marquer une tâche comme terminée
- ✅ Supprimer une tâche
- ✅ Tâches urgentes avec validation
- ✅ Stockage persistant JSON
- ✅ Statistiques des tâches
- ✅ 15+ tests unitaires

## 📂 structure du projet

application_gestion_tache/
├── lib/
│   ├── exceptions/
│   │      ├──exceptions_tache.dart 
│   ├── models/
│   │      ├──tache.dart
│   │      ├──tache_urgente.dart  
│   ├── repositories/
│   │      ├──repertoire_taches.dart   
│   ├── services/
│   │      ├──service_taches.dart   
│   └── task_manager_cli.dart 
├── test/                   
│   └── test_tache.dart      
├── .github/workflows/ci.yml      
├── .gitignore              
├── pubspec.yaml
├── analysis_options.yaml       
└── README.md            

## 🛠️ Installation

```bash
# Cloner le dépôt
git clone https://github.com/votre-username/application_gestion_tache.git
cd application_gestion_tache

# Installer les dépendances
dart pub get


Commandes disponibles :
============================================================
  ajouter <titre> <priorite> [dateLimite] [--urgente] [--raison]
    Ajoute une nouvelle tâche
    priorite : faible, moyenne, élevée
    dateLimite : AAAA-MM-JJ (optionnel)
    --urgente : Marque la tâche comme urgente
    --raison : Raison de l'urgence (obligatoire si --urgente)
  lister [--trier: priorite|date]
    Liste toutes les tâches
  terminer <id>
    Marque une tâche comme terminée
  supprimer <id>
    Supprime une tâche
  stats
    Affiche les statistiques des tâches
  effacer
    Supprime toutes les tâches (demande confirmation)
  aide
    Affiche ce message d'aide
  quitter
    Quitte l'application