# Médias et transferts

## 7. Médias, assets et transferts reprenables

-   Redimensionner les images avant upload lorsque cela est acceptable ;
    proposer un aperçu et laisser l'utilisateur choisir pour les
    documents où la fidélité est importante.
-   Utiliser WebP/AVIF avec fallback adapté aux clients ; ne pas
    supposer que tous les navigateurs/appareils les gèrent de la même
    façon.
-   Ajuster qualité et dimensions selon l'usage, pas avec un seuil fixe
    universel.
-   Supprimer les métadonnées EXIF non nécessaires, notamment les
    données de localisation, en tenant compte des besoins métier.
-   Définir explicitement dimensions et ratio d'affichage ; charger
    paresseusement les médias hors écran.
-   Utiliser des miniatures et différer les originaux lourds.
-   Pour les gros fichiers, préférer un protocole de transfert
    reprenable (par exemple tus ou multipart avec offsets vérifiés).
-   Vérifier taille, type réel, intégrité/checksum et autorisation côté
    serveur.
-   Rendre les opérations de finalisation idempotentes ; nettoyer les
    uploads abandonnés avec une politique documentée.
-   Adapter la taille des chunks aux mesures réseau et au coût de
    reprise ; les tailles 256--512 Ko en réseau lent sont un point de
    départ, pas une constante.
-   Limiter les transferts concurrents et permettre
    pause/reprise/annulation.
-   Pour les téléchargements, prévoir reprise par plages (`Range`)
    lorsque serveur et client le supportent, et vérifier la cohérence du
    fichier final.
