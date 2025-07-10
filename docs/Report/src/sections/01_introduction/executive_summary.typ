= Executive summary

*Objectif du projet*\
Dans le domaine de la navigation autonome, une machine doit non seulement comprendre sa position dans un environnement, mais on veut également qu'elle puisse y reconnaître des objets pertinents. L'objectif de ce projet est de développer un système combinant SLAM et YOLO permettant de *reconstruire une carte 3D annotée sémantiquement à partir d'un flux vidéo monoculaire*.
Le système vise à annoter les objets détectés dans l'environnement 3D avec une précision suffisante pour, à terme, permettre une navigation vers un objet cible.

*Méthodologie*\
Le système repose sur *deux modules parallèles* travaillant sur les mêmes images :

- Le module *SLAM* (Simultaneous Localization and Mapping) estime la pose de la caméra image par image, reconstruit des points 3D via triangulation, et affine la reconstruction par optimisation (bundle adjustment).
- Le module *YOLOv11* détecte les objets présents dans les images et fournit pour chaque boîte détectée une classe et une confiance.

Les deux modules sont ensuite couplés par une méthode d'association basée sur la projection des points 2D dans les bounding boxes. Il en résulte des points 3D auxquels sont associés des labels d'objets.

*Résultats*\
Le système développé est *fonctionnel* et permet de générer une reconstruction 3D enrichie d'annotations sémantiques à partir de séquences monoculaires. Les objets reconnus sont visibles dans le nuage de points exporté.
L'objectif défini n'est pas atteint. En effet, une comparaison des distances entre le nuage de points généré et celui fourni dans le dataset nous indique une erreur moyenne de *50cm* (@exec_summary_visualization). Cependant, les différentes améliorations possible montrent qu'une meilleure précision peut être atteinte. 

#figure(
image("../../img/export_2.png", width: 70%),
caption: [Carte 3D générée par le système (rouge) comparée à la groundtruth fournie dans le dataset (gris)]
) <exec_summary_visualization>

