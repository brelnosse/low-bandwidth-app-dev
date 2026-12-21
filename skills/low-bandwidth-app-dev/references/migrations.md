# Migrations, mises à jour et compatibilité

## Principe

Les utilisateurs en réseau lent peuvent conserver une ancienne version longtemps. Une mise à jour ne doit pas rendre leurs données locales ou leurs requêtes en attente illisibles.

## Stockage local et outbox client

- Versionner le schéma local et le format des entrées d'outbox.
- Préserver les mutations en attente, leurs identifiants stables, leurs clés d'idempotence et leur propriétaire de compte.
- Rendre les migrations locales atomiques ou explicitement reprenables ; ne jamais laisser un schéma partiellement migré être utilisé comme s'il était valide.
- Tester migration avec outbox vide, outbox remplie, entrée `sending`/`unknown`, pièces jointes en attente et données proches des limites de stockage.
- Définir le comportement si l'application est interrompue pendant la migration ou manque d'espace.
- Ne supprimer les anciennes colonnes/formats qu'après une période de compatibilité et une preuve que les clients concernés ont migré, si cette information est disponible.

## Base de données et API backend

- Appliquer si possible une stratégie expand → migrate → contract : ajouter des structures compatibles, déployer code lisant/écrivant les deux formats si nécessaire, migrer les données, puis retirer l'ancien format lors d'une phase ultérieure.
- Éviter une modification backend qui casse immédiatement les applications mobiles encore installées.
- Versionner les contrats et événements ; définir les versions minimale et maximale supportées lorsque pertinent.
- Rendre les migrations idempotentes ou détecter précisément leur état d'avancement.
- Prévoir sauvegarde, vérification post-migration, reprise et procédure de réparation.
- Ne jamais exécuter une migration destructive contre la production pendant un audit ou une validation du skill.

## Retour arrière et récupération

- Documenter si le retour arrière est réellement sûr. Une migration `down` n'est pas automatiquement sans perte.
- Lorsque le retour arrière est impossible, définir une stratégie forward-fix, les sauvegardes nécessaires et la procédure de récupération.
- Tester la restauration sur un environnement isolé lorsque l'application ou les données le justifient.
- Conserver la compatibilité des clés d'idempotence et références métier pendant toute la fenêtre de reprise des clients.

## Déploiement progressif

- Ordonner les changements client, API, base de données et workers pour assurer la compatibilité pendant le chevauchement des versions.
- Utiliser des feature flags pour réduire le risque fonctionnel, jamais comme substitut à l'autorisation backend.
- Déployer progressivement lorsque les outils le permettent et surveiller erreurs, migrations échouées, outbox bloquées et anciennes versions.
- Définir les conditions d'arrêt, de rollback ou de forward-fix.

## Preuves attendues

- Version du schéma avant/après.
- Résultat des tests de migration et de reprise après interruption.
- Test de compatibilité entre versions client/API.
- Vérification de conservation des entrées d'outbox et références d'idempotence.
- Procédure de retour arrière ou de forward-fix documentée et, lorsque possible, testée.
