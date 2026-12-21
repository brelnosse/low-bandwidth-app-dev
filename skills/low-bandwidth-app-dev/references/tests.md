# Tests et validation

## 11. Tests et validation

### Tests automatisés

-   Tests unitaires de l'outbox, de l'idempotence, du refresh token et
    des transitions d'état.
-   Tests d'intégration avec coupure entre envoi et réponse.
-   Tests de duplication, désordre et retard des webhooks.
-   Tests de conflits multi-appareils, suppression/tombstones et
    synchronisation partielle.
-   Tests de crash/redémarrage pendant une mutation ou un upload.
-   Tests de quota et d'espace disque insuffisant.
-   Tests de régression sur les parcours rapides 4G/fibre.

### Tests réseau

Utiliser des profils contrôlés (latence, débit, perte de paquets, jitter) et des scénarios :

-   2G/EDGE, 3G, réseau lent avec RTT variable.
-   Online → offline → online à chaque étape critique.
-   Coupure pendant upload, téléchargement, authentification et paiement.
-   Réseau présent mais DNS/API indisponible.
-   Changement Wi-Fi/données mobiles et changement de type de réseau.
-   Pertes de paquets isolées et en rafales, jitter et débits fluctuants.
-   Débits montants et descendants asymétriques, notamment pendant les
    uploads de documents/photos.
-   Première connexion après expiration du keep-alive : résolution DNS,
    établissement TCP/TLS et éventuelle négociation HTTP.
-   DNS lent/indisponible, handshake TLS interrompu, certificat invalide,
    portail captif et API inaccessible malgré un réseau annoncé connecté.
-   Passage arrière-plan/écran verrouillé, suspension de l'application,
    reprise après réveil et fermeture forcée par le système.
-   Reprise après plusieurs minutes/heures hors ligne.

Profils de départ synthétiques, à remplacer ou calibrer avec des mesures
terrain. Les chiffres sont des paramètres de test reproductibles, pas des
caractéristiques garanties de la 2G ou de la 3G :

| Profil | Débit descendant | Débit montant | RTT | Jitter indicatif | Perte |
|---|---:|---:|---:|---:|---:|
| 2G/EDGE lent | 100 kbit/s | 30 kbit/s | 800 ms | 200 ms | 2 % |
| 3G modeste | 750 kbit/s | 150 kbit/s | 300 ms | 80 ms | 1 % |
| Instable | 200 kbit/s | 50 kbit/s | 1 500 ms | 500 ms | 10 % + rafales |

Exécuter chaque scénario avec connexion froide (DNS/TLS à établir) et
connexion réutilisée, puis comparer. Tester aussi des variations brutales
du débit et des coupures à différents moments d'une requête.

DevTools « Slow 3G » est utile mais ne reproduit pas parfaitement les
réseaux radio réels. Compléter avec des appareils physiques, cartes
SIM/opérateurs et lieux représentatifs lorsque possible.

### Critères d'acceptation

Pour chaque parcours critique, documenter :

-   Ce que l'utilisateur voit avant, pendant et après une coupure.
-   Si l'action est enregistrée localement, envoyée, confirmée ou en état inconnu.
-   Comment éviter les doublons.
-   Comment reprendre et réconcilier.
-   Quel est le comportement après expiration de session.
-   Quelles données peuvent être périmées et comment cela est indiqué.
-   Les budgets de temps, données, mémoire et batterie mesurés.

### Tests de migration et de mise à jour

- Mettre à jour une version contenant une outbox non vide et vérifier que chaque mutation, clé d'idempotence et pièce jointe reste récupérable.
- Interrompre volontairement une migration locale à plusieurs points, redémarrer l'application et vérifier une reprise sûre ou un retour à l'ancien schéma.
- Simuler un stockage presque plein pendant une migration.
- Tester la compatibilité ancienne application/nouvelle API et nouvelle application/API compatible pendant la période de chevauchement.
- Tester une mise à jour avec une mutation à l'état `sending` ou `unknown`.
- Tester la stratégie de rollback si elle est supportée ; sinon vérifier la procédure de forward-fix.
- Ne jamais considérer une migration comme sûre sur la seule base de son exécution réussie une fois.

### Tests de qualité architecturale

- Vérifier les frontières des modules touchés et l'absence de dépendances circulaires lorsque les outils le permettent.
- Tester les contrats entre stockage, synchronisation, API et workers.
- Vérifier qu'une politique d'erreur/retry n'est pas dupliquée ou contradictoire.
- Comparer les tests, dépendances et complexité avant/après ; justifier les augmentations importantes.
- Vérifier qu'une fonctionnalité existante reste accessible et que les changements ne modifient pas les règles métier hors périmètre.

### Vérification du rapport et des preuves

- Exécuter le vérificateur avec `-Strict`.
- Vérifier les codes de sortie : `0` rapport structurellement valide et exigences critiques traitées ; `1` erreur de forme ou preuve manquante/invalide ; `2` exigence critique encore bloquante.
- Tester le vérificateur sur un rapport valide, un identifiant inconnu, une ligne dupliquée, une preuve manquante, une date invalide et une exigence critique non conforme.
- Rappeler que le vérificateur contrôle la structure et les métadonnées, pas l'authenticité d'une sortie de commande.

### Outils de simulation

Choisir selon la pile du projet et ne rien installer sans accord.

| Besoin | Outil possible |
|---|---|
| Coupure et mode hors ligne en Web | Playwright, `context.setOffline()` |
| Latence, débit, coupure entre client et API | Toxiproxy |
| Perte de paquets et jitter sous Linux | `tc netem` (droits root) |
| Application Android | Émulateur, options `-netspeed` et `-netdelay` |
| Réponse perdue après exécution serveur | Test d'intégration qui coupe la réponse après le commit |
