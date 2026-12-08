# BatTrap Messenger

Messagerie Flutter en développement, pensée pour combiner échanges locaux à proximité et communication via Internet.

## Plateformes ciblées
- Android
- iOS (cible prévue ; non validée à ce stade)

## Technologies actuelles
- Flutter / Dart
- Nearby (intégration expérimentale pour les appareils proches)
- SharedPreferences pour les données locales simples
- File Picker et Path Provider

## État actuel
- Interface de base avec onglets Messages, À proximité et Profil.
- Création de conversations locales simples.
- Première intégration de découverte/connexion Nearby, messages et transferts de fichiers, à tester sur appareils réels.
- Build Android réussi lors de la compilation GitHub Actions n°12.

## Pas encore implémenté ou validé
- Comptes et synchronisation Internet.
- Conversations de groupe persistantes et communautés avec rôles/salons.
- Accusés de réception, réactions, réponses et recherche complète.
- Notes vocales, appels audio et notifications push.
- Chiffrement de bout en bout vérifié.
- Réception et gestion complète des fichiers.

Voir [la feuille de route](docs/FEATURE_ROADMAP.md) et [l'architecture cible](docs/ARCHITECTURE.md).

## Principe produit
Conserver l'interface générale existante et ajouter les fonctions par étapes. Pas de stories façon Snapchat, snaps, filtres Snapchat ni fonctionnalités vidéo.
