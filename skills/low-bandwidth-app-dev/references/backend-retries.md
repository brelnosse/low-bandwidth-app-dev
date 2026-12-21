# Backend, API et retries

## 8. Backend, API et protocole réseau

-   Réduire les waterfalls : agréger les données nécessaires à un écran
    lorsque cela réduit réellement les RTT sans créer de payload
    excessif.
-   Paginer (curseur si adapté), projeter les champs et limiter les
    données renvoyées.
-   Débouncer les recherches et annuler les requêtes devenues obsolètes
    avec `AbortController` lorsque supporté.
-   Utiliser compression HTTP pour les réponses texte ; mesurer le gain
    CPU/bande passante.
-   Ne pas supposer que le client peut définir librement
    `Content-Encoding` avec Fetch : la compression des requêtes
    montantes nécessite un support explicite du client, du proxy et du
    serveur, ou un format applicatif convenu.
-   Configurer `Cache-Control`, ETag et `Last-Modified` pour les
    ressources appropriées.
-   Réutiliser les connexions lorsque la pile HTTP le permet ;
    configurer TLS, DNS, HTTP/2 ou HTTP/3 selon les clients, proxies et
    infrastructures réellement supportés.
-   Ne pas forcer HTTP/3 ni une optimisation de protocole sans mesure de
    compatibilité et de bénéfice.
-   Définir des timeouts distincts : établissement de connexion, attente
    de réponse, transfert et durée totale. Les valeurs 15--30 s peuvent
    servir de point de départ pour certains appels, mais doivent
    dépendre du parcours et du réseau.
-   Définir une politique distincte par classe d'opération :
    -   `GET`/`HEAD` : retries bornés possibles sur erreurs réseau, timeout,
        `408`, `429` et certains `5xx` ; respecter `Retry-After`.
    -   Mutation idempotente : retry uniquement avec une clé d'idempotence
        stable et le même payload logique.
    -   Mutation non idempotente : aucun retry automatique après un résultat
        ambigu ; interroger d'abord le serveur ou demander une résolution.
    -   Paiement/commande/réservation : réconcilier l'état de l'intention
        existante avant toute nouvelle soumission.
    -   Upload reprenable : reprendre à partir de l'offset confirmé et
        vérifier l'identité/le checksum du morceau avant de le renvoyer.
-   Appliquer un backoff exponentiel avec jitter aux erreurs transitoires ;
    respecter `Retry-After` pour `429` et les réponses qui le fournissent.
    Ajouter un plafond de durée totale, pas seulement un nombre d'essais.
-   Point de départ configurable pour les appels ordinaires : délai de base
    1 s, plafond 60 s et jusqu'à 5 tentatives en ligne. Ces valeurs ne sont
    pas des constantes universelles : ajuster par opération, budget de
    latence, coût réseau et criticité. Ne pas consommer de tentative hors
    ligne et persister l'échéance/le compteur si les retries survivent au
    redémarrage.
-   Après épuisement : passer une lecture en erreur récupérable ; passer une
    mutation au résultat `unknown` si le serveur peut l'avoir exécutée, ou
    `needs_review` si une décision métier est nécessaire. Ne jamais
    transformer automatiquement `unknown` en `failed`.
-   Si aucune tentative n'a pu atteindre le serveur (échec DNS ou de
    connexion avant envoi), laisser la mutation `pending`.
-   Ne pas réessayer automatiquement les 4xx permanentes. Traiter `401`
    séparément avec un renouvellement de session unique et contrôlé ;
    `403` ne doit pas boucler en retry. Corriger la cause d'une erreur de
    validation avant une nouvelle soumission.
-   Prévenir les tempêtes de retries après une reconnexion : limiter la
    concurrence, ajouter du jitter, prioriser les actions critiques et
    appliquer un budget global de retries par appareil/session.
-   Garder l'API compatible avec les anciennes versions encore installées :
    les mises à jour arrivent tard sur ces réseaux. Versionner les contrats
    et déprécier progressivement les champs/endpoints.
-   Pour les effets de bord asynchrones, utiliser un **Transactional
    Outbox Pattern côté serveur** lorsque l'écriture métier en base doit
    déclencher un événement : enregistrer la modification métier et
    l'événement Outbox dans la même transaction de base de données. Ainsi,
    un crash entre le commit métier et la publication ne perd pas l'événement.
-   Faire publier l'outbox serveur par un worker avec prise en charge atomique/lease,
    retries bornés, backoff, métriques et statut de livraison. Prévoir
    archivage ou purge après confirmation, ainsi qu'une DLQ et une procédure
    de replay contrôlée.
-   Considérer la livraison du message comme « au moins une fois » : le
    worker ou le broker peut publier plusieurs fois. Chaque consommateur
    doit dédupliquer avec un `event_id` stable (pattern Inbox/processed
    messages) et rendre ses propres effets idempotents.
-   Préserver l'ordre par agrégat/ressource lorsque le métier l'exige, sans
    imposer un ordre global. Définir comment traiter les événements tardifs
    ou désordonnés.
-   Ne pas prétendre qu'une transaction SQL couvre atomiquement un service
    externe (prestataire de paiement, SMS, email, stockage objet). Utiliser
    une saga, des callbacks/webhooks idempotents et une réconciliation pour
    ces effets distribués.
-   Répondre `202 Accepted` uniquement si la demande a été durablement
    acceptée et fournir un identifiant/statut consultable.
-   Prévoir retries worker, DLQ, idempotence et observabilité.
-   Éviter les réponses `200 OK` qui laissent croire qu'un traitement
    est terminé alors qu'il est seulement planifié.
