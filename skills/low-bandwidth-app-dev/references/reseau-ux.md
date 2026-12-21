# Réseau et expérience utilisateur

## 2. Résilience réseau et changements de connectivité

Traiter les transitions et les faux états « connecté » comme des scénarios normaux :

-   Passage Wi-Fi ↔ données mobiles, 4G ↔ 3G ↔ 2G.
-   Adresse IP ou route réseau modifiée pendant une session.
-   Réseau connecté sans accès Internet (DNS, portail captif, proxy, panne opérateur).
-   Serveur indisponible alors que le réseau fonctionne.
-   Connexion rétablie brièvement puis perdue à nouveau.

Bonnes pratiques :

-   Distinguer état de l'interface réseau, accessibilité Internet et disponibilité de l'API.
-   Déclencher des vérifications réseau légères et bornées ; éviter les pings/pollings agressifs.
-   Écouter les événements de connectivité disponibles sur la plateforme, mais ne pas les considérer comme une preuve d'accès au serveur.
-   À la reconnexion, reprendre les opérations en attente avec limites, backoff et jitter.
-   Ne pas relancer aveuglément une mutation dont le résultat serveur est inconnu.
-   Afficher clairement « hors ligne », « synchronisation en cours », « en attente » et « échec confirmé ».
-   Préserver les saisies et brouillons lors des erreurs réseau.

## 3. Frontend, mobile et UX résiliente

-   Web/React : utiliser le découpage par route (`React.lazy`,
    `Suspense`) si pertinent ; prévoir un `ErrorBoundary` et un
    mécanisme de rechargement contrôlé en cas de chunk manquant.
-   Afficher un feedback léger : état réseau, dernière synchronisation,
    actions en attente et possibilité de réessayer.
-   Distinguer strictement un résultat vide d'une erreur réseau, d'un
    timeout ou d'une donnée non encore synchronisée.
-   Utiliser des états optimistes uniquement pour les actions
    réversibles et dont l'échec peut être expliqué et annulé proprement.
-   Pour les opérations sensibles (paiement, réservation, commande),
    afficher un état « vérification en cours » si le résultat est
    inconnu ; ne pas annoncer un échec sans confirmation serveur.
-   Conserver les brouillons localement de manière sûre.
-   Limiter les animations, scripts tiers et dépendances lourdes.
-   Charger les fonctionnalités secondaires à la demande.
-   Ne pas désactiver arbitrairement des fonctionnalités sur les réseaux
    rapides ; appliquer une amélioration progressive.
