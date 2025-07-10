Plusieurs axes d'amélioration ont été identifiés au cours du projet :

- *Précision de la reconstruction* : l'erreur globale reste élevée. Une meilleure calibration, une gestion plus fine des keypoints et l'intégration de méthodes comme le *loop closure* ou l'optimisation de graphe pourraient améliorer la cohérence spatiale.

- *Robustesse du SLAM* : le système repose sur une base pédagogique de SLAM qui montre ses limites. Migrer vers un SLAM plus robuste (par exemple `ORB-SLAM3` ou `SLAM3R`) permettrait de gagner en fiabilité et en précision.

- *Annotation sémantique plus fine* : le couplage SLAM/YOLO est fonctionnel, mais encore basique. Des améliorations sont possibles pour filtrer les objets dynamiques ou renforcer la cohérence des labels dans le temps.

- *Fonctionnalités non réalisées* : la détection par prompt et le rendu via Gaussian Splatting n'ont pas pu être implémentés mais restent des pistes pertinentes pour enrichir le système dans un travail futur.
