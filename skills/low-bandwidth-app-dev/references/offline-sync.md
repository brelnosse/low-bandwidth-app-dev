# Offline-first et synchronisation

## 4. Architecture offline-first, stockage et synchronisation

### Stockage local

-   Web : IndexedDB pour les données structurées et volumineuses ; Cache
    Storage pour les ressources réseau appropriées.
-   Mobile : SQLite ou stockage persistant adapté ; MMKV convient à
    certains états/clés-valeurs mais ne remplace pas une base
    transactionnelle.
-   Définir les règles de rétention, quotas, migrations et nettoyage.
-   Gérer les erreurs de quota et le stockage indisponible.
-   Persister les brouillons et mutations avant d'indiquer à
    l'utilisateur qu'ils sont enregistrés.
-   Ne pas stocker de secrets ou de données sensibles en clair ;
    utiliser les mécanismes sécurisés de la plateforme lorsque
    nécessaire.

### Outbox client et exécution des mutations

-   Enregistrer durablement les mutations à envoyer dans une outbox.
-   Attribuer un identifiant stable à chaque intention métier ; le
    conserver lors de tous les retries.
-   Suivre des états explicites : `pending`, `sending`, `unknown`,
    `confirmed`, `failed`, `needs_review`.
-   Au redémarrage, passer toute entrée restée `sending` à `unknown` et
    la réconcilier avec le serveur avant tout renvoi.
-   Sortir de `unknown` uniquement sur une réponse du serveur : succès vers
    `confirmed`, refus définitif vers `failed`, opération introuvable vers
    un renvoi avec la même clé, si celle-ci est encore conservée.
-   Rattacher chaque entrée à un compte. Ne jamais envoyer l'outbox d'un
    utilisateur avec la session d'un autre.
-   Versionner le format des entrées ; les mises à jour et migrations ne
    doivent perdre aucune mutation en attente.
-   Utiliser FIFO lorsque l'ordre est requis par ressource ; ne pas
    imposer un ordre global inutile.
-   Définir les dépendances entre opérations (ex. création avant
    modification).
-   Borner la concurrence, généralement 1--2 transferts simultanés sur
    les profils très lents.
-   Prévoir reprise après fermeture/crash de l'application et traitement
    des entrées bloquées.
-   Ne jamais supposer que le client peut exécuter des tâches en
    arrière-plan à tout moment : les OS peuvent suspendre ou tuer
    l'application.

### Conflits et cohérence

-   Versionner les entités modifiables (version, ETag, `If-Match`)
    lorsque pertinent.
-   Utiliser `409 Conflict` ou `412 Precondition Failed` pour signaler
    les conflits de version.
-   Définir une règle par type de donnée : fusion, arbitrage serveur,
    Last-Write-Wins seulement si acceptable, ou résolution utilisateur.
-   Gérer les suppressions via tombstones afin qu'elles ne
    réapparaissent pas lors d'une synchronisation ultérieure.
-   Définir les règles pour modifications concurrentes depuis plusieurs
    appareils.
-   Prévoir synchronisation partielle, reprise par curseur/checkpoint,
    déduplication et versionnement du protocole.
-   Ne jamais écraser silencieusement une modification distante par une
    copie locale périmée.

### Cache

-   Cache-First pour les assets statiques versionnés.
-   Pour les données métier, choisir Network-First ou
    Stale-While-Revalidate selon leur criticité et afficher leur date de
    fraîcheur.
-   Définir TTL, invalidation, versionnement et stratégie en cas de
    cache corrompu.
-   Ne pas afficher comme actuelle une donnée périmée sans l'indiquer.
-   Sur déconnexion de session, appliquer une politique explicite de
    purge ou de conservation locale ; la purge seule ne constitue pas
    une garantie de sécurité.
