# Sécurité

## 6. Authentification, sessions et sécurité

-   Prévoir l'expiration des access tokens pendant une coupure et le
    renouvellement contrôlé.
-   Éviter les boucles de refresh : une seule tentative de
    renouvellement concurrente par session, puis reprise des requêtes
    autorisées.
-   Si le refresh token est invalide/révoqué, demander une
    réauthentification sans perdre les brouillons non sensibles.
-   Ne pas mettre en file hors ligne les opérations nécessitant une
    autorisation qui pourrait expirer sans vérifier les droits au moment
    du traitement serveur.
-   Protéger les tokens : stockage sécurisé natif sur mobile ; sur Web,
    privilégier une architecture de session adaptée (par exemple cookies
    `HttpOnly`, `Secure`, `SameSite` lorsque possible) plutôt que le
    stockage de secrets durables dans `localStorage`.
-   Appliquer autorisation et validation côté serveur ; le client hors
    ligne n'est jamais une autorité.
-   Chiffrer les données locales sensibles si le modèle de menace
    l'exige, protéger les clés et prévoir leur rotation/suppression.
-   Définir une politique pour appareils partagés, déconnexion,
    révocation à distance et données mises en cache.
-   Les mécanismes anti-bot doivent avoir un fallback et ne pas bloquer
    automatiquement les utilisateurs légitimes sur IP mobiles partagées
    (CGNAT).
-   Turnstile/reCAPTCHA et leurs seuils dépendent de la configuration et
    doivent être calibrés sur des données réelles ; ne pas considérer un
    score comme une preuve.
-   Compléter par rate limiting côté serveur, validation, détection
    d'abus et journalisation proportionnée.
