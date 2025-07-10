Plusieurs axes d'amélioration ont été identifiés au cours du projet :

- *Précision de la reconstruction* : l'erreur globale reste élevée. L'intégration de méthodes comme le *loop closure* ou l'optimisation de graphe pourraient améliorer ceci.

- *Robustesse du SLAM* : le système repose sur une base pédagogique de SLAM. Migrer vers un SLAM plus robuste (ex. `ORB-SLAM3` ou `SLAM3R`) permettrait de gagner en fiabilité et en précision.

- *Annotation sémantique plus fine* : le couplage SLAM/YOLO est fonctionnel, mais encore basique. Des améliorations sont possibles pour filtrer les objets dynamiques ou renforcer la cohérence des labels dans le temps.
