# Cadrage, performance et appareils

## 0. Cadrer la plateforme et les scénarios

Avant toute recommandation, identifier :

-   Plateforme : Web/PWA, React Native, Flutter, Android/iOS natif, backend.
-   Navigateurs/versions et appareils minimum supportés.
-   Type de réseau, latence, débit, perte de paquets et fréquence des coupures.
-   Parcours critiques et opérations qui doivent fonctionner hors ligne.
-   Données pouvant être mises en cache, leur durée de validité et leur sensibilité.
-   Opérations irréversibles ou financières.
-   Contraintes de batterie, RAM, stockage et coûts data.

Ne pas appliquer indistinctement les mêmes API à toutes les plateformes :

-   Service Workers et IndexedDB concernent le Web/PWA, pas directement React Native.
-   React Native : choisir une persistance adaptée (SQLite, MMKV ou autre) et vérifier les garanties de durabilité.
-   Flutter/natif : utiliser les mécanismes de stockage et de tâches en arrière-plan réellement supportés par la plateforme.
-   `navigator.connection` n'est pas disponible ou fiable partout. Toute adaptation réseau doit avoir un comportement de repli.

## 1. Budgets de performance

Définir des budgets mesurables par parcours, puis les valider sur les
appareils et réseaux cibles.

Valeurs de départ possibles, à ajuster selon l'application :

-   App Web : viser un shell initial HTML/CSS/JS critique inférieur à 100 Ko compressés ; viser moins de 50 Ko de JavaScript critique lorsque réaliste.
-   Réponses API : viser 15--30 Ko maximum pour les réponses usuelles ; paginer et projeter les champs.
-   Démarrage : réduire les dépendances séquentielles ; limiter les requêtes critiques, sans transformer un plafond arbitraire en règle universelle.
-   Miniatures : viser moins de 30 Ko lorsque la qualité le permet ; images principales adaptées au besoin réel.
-   Mesurer séparément octets transférés, temps avant interaction, latence, temps de traitement et consommation CPU.

Ne pas optimiser uniquement les tailles : sur un RTT élevé, chaque
aller-retour supplémentaire peut coûter davantage que quelques
kilo-octets.

## 9. Appareils modestes, batterie et stockage

-   Tester sur des appareils avec RAM, CPU et stockage limités.
-   Réduire le travail au démarrage, les dépendances, les animations et
    les calculs sur le thread principal.
-   Éviter les décodages d'images trop grandes et les listes non
    virtualisées.
-   Borner mémoire des caches, taille des bases locales et nombre
    d'éléments en mémoire.
-   Gérer explicitement manque d'espace, erreurs d'écriture et quotas.
-   Limiter le polling, les réveils en arrière-plan et les retries ;
    utiliser les mécanismes de tâches planifiées propres à la
    plateforme.
-   Éviter la compression/chiffrement coûteux sur le thread UI ; mesurer
    l'impact CPU et batterie.
-   Respecter les restrictions d'exécution en arrière-plan d'Android/iOS
    et prévoir une reprise au prochain lancement.
-   Fixer un budget de taille d'installation et de mise à jour.
-   Prévoir un déploiement progressif et une désactivation à distance des
    fonctions défaillantes, avec valeurs par défaut utilisables hors
    ligne.
-   Les feature flags doivent avoir des valeurs locales sûres et
    documentées. Charger la configuration distante en arrière-plan et
    conserver, si nécessaire, un dernier snapshot versionné avec une durée
    de fraîcheur explicite ; ne pas bloquer le démarrage sur sa récupération.
-   Si la configuration est consommée hors ligne, protéger son intégrité
    (par exemple signature vérifiable), gérer son expiration et prévoir un
    repli local déterministe. Une configuration distante absente ou invalide
    ne doit pas activer implicitement une fonctionnalité risquée.
-   Ne jamais utiliser un feature flag client comme contrôle d'autorisation
    ou de sécurité : les droits, limites et décisions sensibles restent
    vérifiés côté serveur. Un kill switch distant ne peut pas atteindre un
    appareil hors ligne ; les protections critiques doivent donc aussi
    exister côté backend.
-   Versionner le schéma de configuration et définir la compatibilité avec
    les anciennes versions installées. Tester les migrations et le
    comportement lorsque le snapshot est absent, expiré ou plus récent que
    l'application.
