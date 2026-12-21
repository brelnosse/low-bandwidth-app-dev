# Intégrité transactionnelle

## 5. Intégrité transactionnelle, paiements et opérations critiques

Cette section est obligatoire dès qu'une application traite des
paiements, commandes, réservations, soldes, stocks ou opérations non
réversibles.

-   Générer une clé d'idempotence stable côté client pour chaque
    intention métier ; la même clé doit être réutilisée lors des
    retries.
-   Côté serveur, enregistrer atomiquement la clé, l'identité de
    l'opération et son résultat ; appliquer une contrainte d'unicité et
    une durée de rétention définie.
-   Définir le périmètre d'unicité de la clé : au minimum le compte/tenant
    et l'opération ou la route métier concernée. Ne jamais partager une
    clé entre deux intentions métier distinctes.
-   Calculer côté serveur une empreinte stable du payload normalisé et
    associer à la clé l'empreinte, l'état, la référence métier, le résultat
    HTTP final et les métadonnées nécessaires à sa restitution.
-   Réserver la clé atomiquement (contrainte `UNIQUE` et transaction) avant
    d'exécuter les effets métier. Deux requêtes concurrentes avec la même
    clé ne doivent jamais exécuter deux fois l'opération.
-   Donner un bail à toute clé « en cours ». Si le traitement meurt,
    vérifier l'état réel de l'effet (base, prestataire) avant de le
    terminer ou de le relancer. Une clé ne doit ni rester bloquée ni être
    réexécutée à l'aveugle.
-   Définir le contrat de réponse : même clé + même payload + opération
    terminée = restituer le résultat initial ; même clé + même payload +
    traitement en cours = retourner un état consultable (`202 Accepted`
    avec URL de statut, ou `409 Conflict` selon le contrat documenté) ;
    même clé + payload différent = rejeter, par exemple avec `422
    Unprocessable Content`.
-   Si `409` est utilisé pour signaler un traitement en cours, fournir une
    indication de reprise (`Retry-After` et/ou URL de statut). Le client
    doit consulter cette opération, jamais générer une nouvelle clé pour
    contourner le conflit.
-   Définir quels résultats terminaux sont mémorisés et rejoués, y compris
    les échecs métier déterministes. Ne pas mémoriser comme résultat final
    une erreur transitoire survenue avant que l'opération soit prise en
    charge.
-   Conserver les clés au moins aussi longtemps que l'horizon maximal de
    retry/reconnexion prévu. Après expiration, ne jamais accepter
    aveuglément une nouvelle exécution ambiguë : fournir une recherche par
    référence métier/opération ou imposer une réconciliation préalable.
-   Une clé purgée ressemble à une clé neuve. Garder une contrainte
    d'unicité durable sur la référence métier, et réconcilier toute entrée
    d'outbox plus ancienne que la rétention avant de la renvoyer.
-   Protéger soldes, stocks et transitions d'état par transactions et
    contraintes de base de données ; ne pas dépendre uniquement d'un
    verrou distribué.
-   Traiter les webhooks comme potentiellement dupliqués, retardés ou
    désordonnés ; dédupliquer et vérifier leur authenticité.
-   Si le client perd la réponse après l'envoi d'un paiement, considérer
    le résultat comme **inconnu**, puis interroger le serveur ou le
    prestataire avec la référence existante.
-   Ne jamais créer une nouvelle intention de paiement avant d'avoir
    réconcilié l'état de la précédente.
-   Distinguer `accepted`, `processing`, `succeeded`, `failed`,
    `canceled` et `unknown` selon le modèle métier.
-   Fournir un mécanisme de réconciliation serveur et une piste d'audit.
-   Ne pas promettre une livraison « exactly once » de bout en bout ;
    construire plutôt une exécution au moins une fois avec
    déduplication/idempotence.
