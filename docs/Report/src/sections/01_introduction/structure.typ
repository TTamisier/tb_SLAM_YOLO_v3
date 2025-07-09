= Structure du projet
Ce rapport est structuré en trois grandes parties correspondant aux différentes phases du projet :
1. *Analyse* : Cette première partie établit une base de compréhension du domaine et des technologies utilisées. Elle comprend :
  - Une explication du problème SLAM (Simultaneous Localization and Mapping) et de ses variantes visuelles (vSLAM), avec un focus sur les défis associés à une approche monoculaire.
  - Une présentation des algorithmes de détection d’objets (famille YOLO), en lien avec les besoins du système.
  - Une étude du couplage entre SLAM et YOLO : complémentarités, défis techniques, et principes d’association des résultats.
  - Une analyse comparative des datasets considérés (EUROC, TUM, sur-mesure), avec justification du choix final.

2. *Conceptualisation, implémentation et architecture du système* : Cette partie détaille le fonctionnement interne du pipeline développé. Elle se compose de :
  - La description de l’architecture globale du système : modules, échanges de données, enchaînement des étapes.
  - La modélisation des entités manipulées (images, keypoints, points 3D, bounding boxes, labels).
  - L’implémentation des étapes critiques : extraction de features, correspondance, estimation de pose, triangulation, bundle adjustment.
  - L’intégration du module YOLO, son utilisation en inference, et le mécanisme d’annotation des points 3D.
  - Le couplage des modules SLAM et YOLO : logiques d’association et gestion des incohérences.
  - Les choix techniques concernant les bibliothèques utilisées (OpenCV, Ultralytics, g2o) et les adaptations nécessaires.

3. *Validation, analyse critique et perspectives* : La dernière partie est consacrée à l’évaluation du système, ses limites, et les pistes d’amélioration. Elle comprend :
  - Une validation visuelle et quantitative du pipeline SLAM (feature tracking, estimation de pose, triangulation, reprojection error).
  - Une analyse qualitative de l’annotation 3D obtenue par couplage avec YOLO.
  - Une discussion sur les difficultés rencontrées (outils, environnements, implémentations existantes), et leur impact sur le projet.
  - Une évaluation de la complémentarité fonctionnelle SLAM / YOLO (ex. : robustesse, localisation d’objets, cohérence spatio-sémantique).
  - Une ouverture vers des pistes futures (YOLO-World, Gaussian Splatting, interface utilisateur interactive, visualisation temps réel).