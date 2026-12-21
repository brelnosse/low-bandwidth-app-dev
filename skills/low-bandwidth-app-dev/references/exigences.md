# Exigences vérifiables

Une exigence `critique` doit être conforme ou non applicable avant de déclarer l'application compatible.

| ID | Critique | Exigence | Preuve attendue |
|---|---|---|---|
| PERF-01 | non | Budgets mesurables par parcours critique | Budgets écrits et mesures |
| PERF-02 | non | Réponses API paginées, champs projetés | Tailles mesurées |
| PERF-03 | non | Démarrage allégé, chargement à la demande | Taille du bundle ou de l'app |
| NET-01 | non | Interface réseau, accès Internet et API distingués | Test avec API coupée |
| NET-02 | non | Timeouts adaptés par type d'opération | Test de timeout |
| NET-03 | non | Reprise après reconnexion bornée, avec backoff et jitter | Test de reconnexion |
| UX-01 | non | Hors ligne, en attente, synchronisation et échec distingués | Test d'interface |
| UX-02 | non | Vide, erreur et donnée périmée distingués | Test d'interface |
| UX-03 | non | Saisies conservées après coupure ou crash | Test de redémarrage |
| UX-04 | oui | Résultat inconnu jamais affiché comme échec | Test avec réponse perdue |
| SYNC-01 | oui | Mutation persistée avant d'annoncer son enregistrement | Test de crash |
| SYNC-02 | oui | Identifiant stable conservé à chaque retry | Test de retry |
| SYNC-03 | oui | États explicites, sending devient unknown au redémarrage | Test de redémarrage |
| SYNC-04 | oui | Outbox rattachée au compte | Test de changement de compte |
| SYNC-05 | oui | Conflits détectés, aucun écrasement silencieux | Test multi-appareils |
| SYNC-06 | non | Cache avec durée de validité, invalidation et fraîcheur visible | Test du cache |
| TX-01 | oui | Clé d'idempotence réservée atomiquement, périmètre défini | Test de requêtes concurrentes |
| TX-02 | oui | Payload différent rejeté, résultat initial rejoué | Test d'API |
| TX-03 | oui | Clé en cours reprise après un crash serveur | Test de crash |
| TX-04 | oui | Rétention des clés et unicité durable de la référence métier | Test après expiration |
| TX-05 | oui | Soldes, stocks et transitions protégés en base | Test de concurrence |
| TX-06 | oui | Webhooks authentifiés, dédupliqués, tolérants au désordre | Test de doublons |
| TX-07 | oui | Paiement inconnu réconcilié avant nouvelle intention | Test avec réponse perdue |
| API-01 | oui | Retries bornés et définis par classe d'opération | Test des retries |
| API-02 | non | 4xx permanentes non réessayées, Retry-After respecté | Test d'API |
| API-03 | oui | Outbox serveur et consommateurs idempotents pour les effets asynchrones | Test de crash du worker |
| API-04 | non | Anciennes versions de l'app toujours servies | Test de contrat |
| SEC-01 | oui | Tokens dans un stockage sécurisé | Revue avec fichier et ligne |
| SEC-02 | oui | Autorisation et validation côté serveur | Test d'accès refusé |
| SEC-03 | non | Un seul refresh concurrent, sans boucle | Test d'expiration |
| SEC-04 | oui | Rate limiting, déconnexion et appareil partagé traités | Tests ou revue |
| MEDIA-01 | non | Images redimensionnées, miniatures, chargement différé | Mesure des tailles |
| MEDIA-02 | non | Gros transferts reprenables et vérifiés côté serveur | Test de coupure d'upload |
| DEV-01 | non | Listes virtualisées, caches bornés, quota géré | Test de stockage plein |
| DEV-02 | non | Feature flags avec valeurs locales sûres | Test sans configuration |
| OBS-01 | non | Latence, erreurs, retries et outbox bloquée mesurés | Extrait de métriques |
| OBS-02 | oui | Aucun token ni donnée personnelle dans les logs | Revue des logs |
| TEST-01 | oui | Coupure entre envoi et réponse testée | Sortie du test |
| TEST-02 | oui | Doublons, désordre et redémarrage testés | Sortie des tests |
| TEST-03 | non | Parcours critiques testés sur profils lents | Mesures par profil |
| TEST-04 | oui | Aucune régression par rapport à l'état initial | Sorties avant et après |
| MIG-01 | oui | Outbox, pièces jointes, clés d'idempotence et propriétaires de compte conservés lors d'une mise à jour | Test de migration avec mutations en attente |
| MIG-02 | oui | Migration interrompue récupérable, sans état partiel utilisé | Test d'interruption/redémarrage |
| MIG-03 | oui | Compatibilité des schémas et contrats pendant le chevauchement des versions client/API | Tests de contrats croisés |
| MIG-04 | non | Stratégie de rollback ou forward-fix documentée et vérifiée | Procédure et test de récupération |
| ARCH-01 | non | Frontières de modules cohérentes, responsabilités claires, pas de cycle ajouté | Revue/outil d'analyse des dépendances |
| ARCH-02 | non | Pas de duplication contradictoire des règles métier, retry, idempotence ou synchronisation | Revue et tests ciblés |
| ARCH-03 | non | Classification des erreurs et politiques transversales cohérentes | Tests unitaires et revue des appels |
| ARCH-04 | non | Toute restructuration importante est justifiée et documentée, sans complexité injustifiée | Plan et ADR |
| PROOF-01 | oui | Preuves conformes au modèle : ID, date UTC, commit, environnement, commande/méthode, résultat et constat | Vérification automatique du rapport |
