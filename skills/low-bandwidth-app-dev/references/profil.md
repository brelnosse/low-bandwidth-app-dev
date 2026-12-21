# Profil du projet

Le profil décrit les besoins du projet, pas les mécanismes déjà codés. Des
paiements sans idempotence activent le bloc `PAIEMENTS` : c'est une lacune.

| Bloc | Ce que le projet fait | Exigences activées | Indices à chercher |
|---|---|---|---|
| PAIEMENTS | Paiements, commandes, réservations, soldes, stocks | TX-01 TX-02 TX-03 TX-04 TX-05 TX-06 TX-07 UX-04 | SDK de paiement, tables de commandes ou de soldes, README |
| ECRITURES | Le client crée ou modifie des données | SYNC-02 TX-01 TX-02 TX-03 TX-04 UX-04 TEST-01 TEST-02 | Routes POST/PUT/PATCH/DELETE, formulaires |
| HORSLIGNE | Saisie ou usage attendu sans connexion | SYNC-01 SYNC-02 SYNC-03 SYNC-04 SYNC-05 MIG-01 MIG-02 | Besoin métier, formulaires de terrain, stockage local |
| COMPTES | Comptes et sessions | SEC-01 SEC-03 | Login, tokens, rôles |
| MEDIAS | Images, fichiers, uploads | MEDIA-01 MEDIA-02 | Champs fichier, stockage objet, assets lourds |
| ASYNC | Workers, files, webhooks, emails ou SMS différés | API-03 TX-06 | Files de messages, tâches planifiées, routes webhook |

Les exigences absentes de ce tableau s'appliquent toujours.

- Réponses : `oui`, `non`, `inconnu`. `inconnu` garde le bloc actif.
- `non` demande des indices (ce qui a été cherché) et une justification.
- L'absence d'une bibliothèque ne suffit pas : vérifier le README, le schéma et demander à l'utilisateur ce qui vit hors du dépôt.
- Refaire le profil si le périmètre du code change.
