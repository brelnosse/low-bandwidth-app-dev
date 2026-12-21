# Observabilité

## 10. Observabilité et diagnostic en production

Mesurer sans collecter de données personnelles inutiles :

-   Type de réseau déclaré/détecté lorsque disponible, et niveau de confiance de cette information.
-   Latence API (p50/p95/p99), taux d'erreur et timeouts par endpoint.
-   Octets envoyés/reçus et taille des payloads.
-   Nombre de retries, durée et résultat des synchronisations.
-   Taille/âge de l'outbox et mutations bloquées.
-   Taux de reprise et d'échec des uploads.
-   Résultats inconnus des opérations critiques et délais de réconciliation.
-   Erreurs par version d'application, OS et classe d'appareil.

Pratiques :

-   Utiliser des identifiants de corrélation entre client, API, worker et prestataire.
-   Éviter de journaliser tokens, documents, données personnelles ou contenus sensibles.
-   Définir des seuils d'alerte et des tableaux de bord orientés parcours métier.
-   Prévoir des métriques offline agrégées qui seront envoyées lorsque la connexion revient.
-   Vérifier que la télémétrie elle-même ne consomme pas excessivement la bande passante.
