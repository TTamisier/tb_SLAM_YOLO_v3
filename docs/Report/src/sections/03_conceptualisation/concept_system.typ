== Conceptualisation du système

#figure(
  image("../../img/diagrams/system_pipeline.png"),
  caption: [Graphique représentant les différents modules du système]
) <system_conception>

Le système est organisé en deux grands modules :
- *Le module SLAM*, chargé de reconstruire l'environnement 3D et de localiser la caméra.
- *Le module YOLO*, chargé de détecter les objets dans chaque frame.

Ces deux modules travaillent en parallèle sur le flux vidéo. Les résultats de la détection d'objets sont ensuite associés aux features 3D issues du SLAM pour produire une carte 3D annotée (@system_conception).

== Détail des modules

=== Module SLAM

Le module SLAM (Simultaneous Localization and Mapping) a pour objectif de reconstruire une carte 3D de l'environnement à partir d'un flux vidéo monoculaire. Il permet également de suivre la trajectoire de la caméra dans cet environnement.

Le module prend en entrée une séquence d'images extraites du flux vidéo.

Le traitement se décompose en deux grandes phases : les algorithmes frontend et backend, dont le fonctionnement est décrit dans la section "Comment fonctionne le vSLAM". En résumé, la pipeline du module ressemble à ceci :

- Extraction des features (@feature_extraction_on_euroc)
- Appariement des features entre images successives
- Estimation de la pose de la caméra
- Triangulation → reconstruction de points 3D
- Optimisation backend (bundle adjustment, loop closure, pose graph optimisation)

#figure(
  image("../../img/image_with_keypoints_2.png", width: 70%),
  caption: [Extraction de feature sur une image tirée du dataset EUROC]
) <feature_extraction_on_euroc>

En sortie, le module produit :
- *Nuage de points 3D* : ensemble de points 3D reconstruits représentant l'environnement.
- *Trajectoire de la caméra* : historique des positions et orientations de la caméra dans le référentiel global.

Ces résultats sont ensuite utilisés pour associer les objets détectés par YOLO à des positions 3D dans l'environnement.

=== Module YOLO

Le module YOLO (You Only Look Once) s'occupe de la détection d'objets dans les images du flux vidéo.

Il permet d'identifier et de localiser les objets présents dans chaque image en temps réel (@yolo_example_tumrgbd). Ces informations sont exploitées pour enrichir la carte 3D produite par le SLAM avec des annotations sémantiques.

#figure(
  image("../../img/yolo_example.png", width: 70%),
  caption: [Détection YOLO des classes présente sur une image tirée du dataset TUM-RGBD]
) <yolo_example_tumrgbd>

Le module prend en entrée les images du flux vidéo, idéalement synchronisées avec celles utilisées par le module SLAM.

En sortie, pour chaque image :
- une liste de boîtes englobantes,
- la classe associée à chaque boîte (ex : "chaise", "table"", "personne"),
- Un score de confiance pour chaque détection.

=== Association des features

L'association entre les modules SLAM et YOLO permet de relier les objets détectés par YOLO aux informations géométriques extraites par SLAM (@yolo_slam_couplage). L'objectif est de produire une carte 3D enrichie de labels sémantiques, dans laquelle chaque objet détecté est représenté non seulement par sa catégorie, mais également par sa position dans l'espace.

Principe : les deux modules traitent les mêmes images, synchronisées dans le temps.
- Le module SLAM extrait des features 2D (keypoints) dans chaque image, qu'il utilise ensuite pour reconstruire des points 3D via triangulation
- Le module YOLO fournit des boîtes englobantes 2D annotées par des labels.

L'association repose sur la correspondance spatiale dans l'image entre les keypoints 2D extraits par SLAM et les boîtes englobantes des objets détectés par YOLO.

#figure(
  image("../../img/slamXyolo_example.png", width: 70%),
  caption: [Association des keypoints et des classes détectées]
) <yolo_slam_couplage>

La méthode d'association pour chaque image est donc :
- On vérifie pour chaque keypoint SLAM s'il se trouve à l'intérieur d'une boîte englobante d'objets détectés.
- Si c'est le cas, on associe au keypoint (et donc au futur point 3D reconstruit) le label de l'objet correspondant.
- Lors de la reconstruction 3D, ces labels sont propagés aux points 3D correspondants.  Le résultat de cette étape est un nuage de points 3D annoté :
- chaque point 3D peut être associé à un label d'objet (si son origine 2D était associée à une boîte YOLO),
- Les points sans association restent non labellisés (background). Cela permet de visualiser la scène reconstruite avec des objets identifiés spatialement dans l'environnement.