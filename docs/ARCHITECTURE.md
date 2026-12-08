# Architecture cible

## Principe

BatTrap doit rester utilisable sans Internet à proximité, tout en permettant les conversations à distance via Internet. Les deux transports doivent alimenter le même modèle de conversation et le même stockage local.

## Composants

- **Application Flutter** : interface actuelle conservée ; pages et composants évoluent sans refonte visuelle.
- **Stockage local** : base SQLite versionnée pour les comptes en cache, conversations, messages, membres, réactions, pièces jointes et file d'attente sortante.
- **Service Internet** : authentification, base distante, synchronisation temps réel, stockage de fichiers et notifications.
- **Transport Nearby** : découverte et échanges directs avec les appareils proches ; transport opportuniste, pas un serveur mondial.
- **Appels audio** : WebRTC avec signalisation Internet et infrastructure STUN/TURN ; le Bluetooth seul ne remplace pas cette infrastructure.
- **Sécurité** : clés privées protégées sur l'appareil ; chiffrement côté client avant envoi ; serveur limité au stockage et au routage des données chiffrées.

## Flux d'un message

1. Créer un identifiant unique et enregistrer le message localement comme « en attente ».
2. Choisir le transport disponible : Internet ou connexion Nearby.
3. Chiffrer côté client lorsque le protocole E2E sera opérationnel.
4. Envoyer et marquer le message comme envoyé ; traiter les accusés de réception séparément.
5. À la reconnexion, synchroniser les éléments en attente en dédupliquant par identifiant.

## Backend

Un backend tel que Supabase peut fournir Auth, Postgres, Realtime et Storage. Il nécessite un projet configuré, des règles RLS strictes et des variables de configuration. Les clés secrètes de service ne doivent jamais être embarquées dans l'APK. Les appels audio nécessitent en plus la signalisation WebRTC et un service STUN/TURN.

## Règles de sécurité

- Aucun mot de passe stocké en clair.
- Aucun secret serveur dans le dépôt ou l'application.
- Autorisation vérifiée côté serveur pour chaque conversation, salon, pièce jointe et action de modération.
- Chiffrement E2E fondé sur une bibliothèque et un protocole reconnus, jamais sur une cryptographie maison.
- Les groupes exigent une gestion explicite des clés quand un membre rejoint ou quitte le groupe.

## Limites à ne pas masquer

La connexion Nearby existante est expérimentale et ne constitue pas encore une messagerie complète. Une diffusion à tous les appareils connectés n'est pas un groupe persistant. Le chiffrement de transport d'une bibliothèque de proximité ne suffit pas à prouver un chiffrement E2E de bout en bout entre identités. Les appels audio et notifications push ne peuvent pas fonctionner uniquement en Bluetooth.
