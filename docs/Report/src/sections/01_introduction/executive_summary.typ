= Executive summary

== Objectif du projet
Dans le domaine de la navigation autonome, une machine doit non seulement comprendre sa position dans un environnement, mais on veut également qu'elle puisse y reconnaître des objets pertinents. L'objectif de ce projet est de *développer un système combinant SLAM et YOLO* permettant de *reconstruire une carte 3D annotée sémantiquement à partir d'un flux vidéo monoculaire*.
Le système vise à annoter les objets détectés dans l'environnement 3D avec un niveau de précision suffisant pour, à terme, permettre une navigation vers un objet cible.

== Méthodologie
Le système repose sur *deux modules parallèles* travaillant sur les mêmes images :

- Le module *SLAM* (Simultaneous Localization and Mapping) estime la pose de la caméra image par image, reconstruit des points 3D via triangulation, et affine la reconstruction par optimisation (bundle adjustment).
- Le module *YOLOv11* détecte les objets présents dans les images et fournit pour chaque boîte détectée une classe et une confiance.

Les deux modules sont ensuite couplés par une méthode d'association basée sur la projection des points 2D dans les bounding boxes. Si un point clé détecté par SLAM se trouve dans une boîte YOLO, le label correspondant est transféré au point 3D. Le résultat est une *carte 3D annotée*, permettant de localiser des objets dans l'espace.

== Points clés
Les aspects critiques du projet sont :

- *Le couplage SLAM / YOLO* : Associer des points 3D à des détections 2D nécessite une synchronisation précise et une logique d'association robuste.
- *L'optimisation de la reconstruction* : La précision spatiale de la carte repose sur l'optimisation via bundle adjustment, indispensable pour limiter les dérives et améliorer la cohérence globale.
- *La nature exploratoire du projet* : Il n'existe pas de pipeline standardisé pour ce type d'intégration, chaque étape a donc nécessité une phase de prototypage, d'essai-erreur et d'adaptation.

== Résultats
Le système développé est *fonctionnel* et permet de générer une reconstruction 3D enrichie d'annotations sémantiques à partir de séquences monoculaires. Les objets reconnus (chaises, tables, etc.) sont visibles dans le nuage de points exporté, chaque classe étant colorisée.

Cependant, faute de temps, *aucune évaluation chiffrée de la précision* (par rapport au ground truth du dataset EUROC) n'a encore été réalisée. Il reste donc un travail d'évaluation et de calibration pour valider pleinement la précision de la reconstruction.

#figure(
image("../../img/export.png", width: 80%),
caption: [Carte 3D générée par le système. Les points verts sont les points caractéristiques qui n'ont pas de label. Les points de couleurs sont les points qui ont un label et les points rouges sont les différentes pose de la caméra]
) <exec_summary_visualization>

