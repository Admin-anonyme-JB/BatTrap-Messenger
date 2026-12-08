# BatTrap Messenger — feuille de route

Objectif : faire évoluer BatTrap en messagerie hybride (Internet + échanges directs à proximité), sans reprendre les fonctions propres à Snapchat et sans refaire l'interface existante.

## Fonctions prévues

### Messagerie
- Conversations privées et de groupe persistantes.
- Réponses, transferts, réactions, modifications et suppression de messages.
- Accusés d'envoi, de réception et de lecture.
- Recherche dans les conversations, messages épinglés et brouillons.
- Pièces jointes et partage de documents.

### Communauté (inspirée de Discord)
- Espaces/serveurs, salons textuels, rôles et permissions.
- Membres, invitations, modération et messages épinglés.

### Communication (inspirée de WhatsApp/Messenger)
- Notes vocales.
- Appels audio.
- Présence et indicateur de saisie.
- Notifications.
- Demandes de contact, blocage et signalement.

### Profil et statuts
- Profil, avatar et statut texte.
- Statuts temporaires simples (texte/photo), sans stories façon Snapchat, filtres, snaps ou fonctions vidéo.

### Mode hybride
- Internet : comptes, synchronisation multi-appareils, notifications et échanges à distance.
- Hors ligne : découverte et échanges directs à proximité via Nearby/Bluetooth et réseau local.
- Synchronisation différée des messages locaux lorsque la connexion Internet revient.

### Sécurité
- Chiffrement de bout en bout avec bibliothèque cryptographique éprouvée et protocole documenté.
- Vérification des identités/clés, rotation et stockage protégé des clés.
- Règles d'accès côté serveur, limitation des abus et signalement.
- Ne jamais déclarer le chiffrement E2E actif avant que le protocole soit implémenté et testé.

## Ordre de réalisation

1. **Fondations locales** : base de données, schéma versionné, identifiants stables, états de messages, pièces jointes et migrations.
2. **Comptes et synchronisation Internet** : authentification, profils, contacts, conversations persistantes, règles d'accès et synchronisation temps réel.
3. **Fonctions de messagerie** : réactions, réponses, transferts, accusés, recherche, notes vocales et pièces jointes.
4. **Groupes et communautés** : membres, invitations, espaces, salons, rôles et permissions.
5. **Appels audio et notifications** : signalisation, WebRTC, service STUN/TURN et notifications push.
6. **Chiffrement E2E** : échange de clés authentifié, chiffrement des messages et fichiers, vérification et tests.
7. **Mode hybride complet** : file d'attente hors ligne, synchronisation sans doublons, conflits et tests sur deux appareils.

## Critères de qualité

- Conserver les couleurs, la navigation et la structure générale de l'interface existante.
- Chaque fonction doit être réellement reliée à son stockage et à son transport, pas seulement représentée par un bouton.
- Tester Android sur deux appareils avant de déclarer les échanges opérationnels.
- Ne pas exposer de clé serveur ou de secret dans l'application.
- Compiler et analyser le projet à chaque étape ; ne publier un APK qu'après un build réussi.

## État de départ

La version de base contient l'interface Flutter, des conversations locales simples et une première intégration expérimentale de Nearby. La compilation Android n°12 a réussi. Les groupes persistants, la synchronisation Internet, les appels audio et le chiffrement E2E ne sont pas encore implémentés.
