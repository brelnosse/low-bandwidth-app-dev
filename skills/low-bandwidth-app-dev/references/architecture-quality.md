# Qualité architecturale et maintenabilité

## Principes

- Conserver la pile, les conventions et les frontières déjà utiles du projet.
- Séparer clairement présentation, logique métier, accès aux données et transport réseau selon les conventions de la plateforme.
- Faire dépendre les détails techniques des contrats métier, pas l'inverse, lorsque l'architecture existante le permet.
- Éviter les dépendances circulaires, les modules « fourre-tout » et les abstractions sans cas d'usage démontré.
- Ne pas imposer une structure de dossiers, une architecture hexagonale, des microservices ou un bus d'événements si la complexité du projet ne le justifie pas.

## Cohérence des mécanismes transversaux

- Définir une classification cohérente des erreurs : réseau indisponible, timeout avant envoi, résultat serveur inconnu, erreur HTTP transitoire, erreur d'authentification et erreur métier.
- Éviter que chaque écran ou module réimplémente son propre retry, refresh de session, cache ou mécanisme d'idempotence.
- Centraliser les politiques communes dans les composants adaptés à la pile, tout en conservant des règles spécifiques par type d'opération.
- Éviter plusieurs sources de vérité pour le statut d'une mutation, la version d'une entité ou l'état d'une synchronisation.
- Garder les composants de synchronisation testables sans dépendre directement de l'interface utilisateur.

## Contrats et dépendances

- Documenter les contrats entre interface, domaine, stockage, API et workers.
- Vérifier les dépendances réelles avant d'ajouter une bibliothèque ou un service.
- Prévoir la compatibilité des DTO, événements, schémas et versions d'API.
- Ne pas déplacer une règle métier dans le client au seul motif qu'il doit fonctionner hors ligne ; le serveur reste l'autorité pour les droits, soldes et décisions sensibles.

## Décisions architecturales

Pour chaque changement structurel important, produire une courte décision d'architecture (ADR) contenant :
- Contexte et problème observé.
- Options raisonnables examinées, y compris « ne pas changer ».
- Décision retenue et justification.
- Impacts, risques, coûts de maintenance et stratégie de retour arrière/évolution.
- Exigences et tests concernés.

Une restructuration doit corriger une lacune constatée. Préférer des changements incrémentaux, réversibles et limités au périmètre concerné.

## Vérification

- Examiner les dépendances et cycles si des outils sont disponibles.
- Vérifier que les règles métier ne sont pas dupliquées dans plusieurs couches.
- Tester les contrats et les frontières importantes.
- Comparer la complexité et les dépendances avant/après ; documenter toute hausse significative.
- Signaler explicitement les points non vérifiables automatiquement.
