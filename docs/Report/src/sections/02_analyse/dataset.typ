== Analyse des datasets 
Dans le contexte de se projet, deux choix s'offre à nous: 
1. Réaliser un dataset nous-même de sorte à ce qu'il réponde exactement aux critères que nous avons défini
2. Utiliser un dataset standardisé de sorte à gagner du temps et utiliser un dataset professionnel qui a déjà été testé et qui a toute les informations qu'il nous faut. 

=== Les critères
Pour faire ce choix, analysons premièrement ce dont nous avons besoin dans un dataset. 

- Des objets reconnaissable par YOLO 
- Un environnement intérieur 
- Des mesures précises de l'emplacement des différents élément de l'environnement (ground truth)
- Une trajectoire prédéfinie de la caméra qui inclut une boucle pour le "loop closing"

=== Dataset sur mesure
- Endroit intérieur : salle de classe de petite taille
- Mise en place de sorte à faire un parcours simple pour l'agent mobile
- Ground truth mesurée à la main 
- Les objets déjà présent dans la classe ne sont pas tous détectable dans le dataset COCO sur lequel YOLO est entraîné. Seul les chaises seraient présentes.
- Dans l'environnement on ajouterait des objets qui sont dans le dataset COCO pour tester la détection
- La trajectoire serait définie au sol avec des marqueurs comme du ruban adhésif 
- Plusieurs marqueurs de calibration seraient également présent. Ces marqueurs peuvent être des croix faites avec du ruban adhésif 
- Filmer à la main ou grâce à un système qui permettrait d'avoir une hauteur constante et une meilleur stabilité
#figure(
  image("../../img/myDataset_map.png", width: 75%),
  caption: "Planification de la trajectoire de la caméra ainsi que le placement des différents objets à détecter."
)

=== Dataset TUM RGB-D
Le dataset TUM RGB-D, mis à disposition par la Technische Universität München (TUM), est une référence pour l'évaluation comparative des algorithmes de SLAM et de reconstruction 3D. 

Il se compose de séquences filmées à l'aide d'une caméra Microsoft Kinect, qui génère simultanément des flux RGB (images couleur) et depth (cartes de profondeur). Chaque séquence est enrichie de métadonnées essentielles : matrices de calibration intrinsèque et extrinsèque de la caméra, et trajectoires de référence (ground-truth) calculées par un système de motion capture haute précision. Cette ground-truth permet de quantifier rigoureusement les erreurs de localisation et de reconstruction des algorithmes testés. 

Le dataset couvre une plusieurs scénarios, dont certains spécifiquement pertinents pour la navigation robotique. C'est le cas de la séquence "Robot SLAM", où la Kinect est fixée sur un robot mobile Pioneer.

#figure(
  image("Resultant-trajectory-from-the-TUM-RGBD-frb1xyz-using-ORB-SLAM2-Left-image-shows-the.png"),
  caption: [Images extraite du dataset TUM RGB-D avec une représentation SLAM. image extraite du papier "Dynamic Object Removal for Effective Slam" /*@TUM_SLAM_example*/]
)

=== Dataset EUROC 
Le dataset est issu du projet EuRoC MAV Dataset (lien) développé par l'ETH Zürich.
Il a été conçu pour l'évaluation de systèmes de SLAM et de visual-inertial odometry sur des drones.

Nous nous concentrons sur le sous-ensemble Vicon Room 2, adapté à des tests en environnement intérieur contrôlé et proposant une ground-truth plus intéressante.

==== Description générale
Le dataset fournit un ensemble de données incluant :
    - Images stéréo monochromes
    - Données IMU
    - Ground truth précis pour la pose 6D de l'agent et la géométrie 3D de l'environnement
    - Données de calibration complètes

==== Détail des modalités
===== Caméras stéréo
    - Capteurs : Aptina MT9V034, global shutter
    - Résolution : 752 x 480 px
    - Fréquence : 20 FPS
    - Mode : monochrome (nuances de gris)
    - Synchronisation temporelle précise entre les deux caméras

Dans le cadre de ce projet, nous n'utilisons qu'une seule des deux caméras (par exemple cam0), afin de rester cohérent avec une approche monoculaire. 

#figure(
  image("../../img/example_euroc_dataset.png", width: 65%),
  caption: [Exemple d'image tirée du dataset EUROC "v2_01_easy"]
)

Le fait que les images soient en monochrome rendra la détection d'objets via YOLO plus difficile (modèles pré-entraînés typiquement conçus pour des images RGB), mais cette contrainte est acceptable pour l'évaluation de la chaîne SLAM + annotation 3D.

===== Données IMU
- Capteur : ADIS16448 (MEMS IMU)
- Fréquence : 200 Hz
- Mesures fournies :
  - Vitesses angulaires (gyroscope)
  - Accélérations linéaires

Les données IMU peuvent être utilisées pour de la fusion multi-capteurs, mais dans ce projet elles ne sont pas exploitées directement pour la reconstruction 3D (le focus est sur SLAM monoculaire).

===== Ground truth
Le dataset fournit deux types de ground truth utiles pour l'évaluation :
- Pose 6D de l'agent mobile
  - Source : système de motion capture Vicon
  - Données : position (x, y, z) + orientation de la caméra à chaque instant.
  - Utilisation : évaluation de la trajectoire estimée par le SLAM.
- Scan 3D de l'environnement
  - Source : Leica MS50 laser tracker + 3D structure scan
  - Format : fichier .ply (nuage de points 3D dense et précis de l'environnement réel)
  - Utilisation : comparaison qualitative et quantitative avec la reconstruction SLAM.

#figure(
  image("../../img/example_euroc_pcd.png", width: 75%),
  caption: [Nuage de points ground truth de l'environnement du dataset EUROC "v2_01_easy"]
)

===== Calibration
Le dataset fournit l'ensemble des fichiers de calibration nécessaires :
    - Intrinsèques des caméras (focale, distorsion, etc.)
    - Extrinsèques caméra-IMU
    - Alignement spatio-temporel des différentes sources
Cette calibration garantit la possibilité d'un traitement cohérent et précis entre les différentes modalités.

==== Organisation des fichiers
- `cam0/` : données de la caméra 1
  - `data/` : images 20 FPS, 752x480 px, monochrome
  - `data.csv` : timestamps
  - `sensor.yaml` : calibration intrinsèque + extrinsèque
- `cam1/` : idem caméra 2
- `imu0/` :
  - `data.csv` : données IMU (accélération + vitesse angulaire)
  - `sensor.yaml` : calibration IMU
- `pointcloud0/` :
  - `data.ply` : nuage de points 3D dense de l'environnement
  - `sensor.yaml` : calibration du scan 3D
- `state_groundtruth_estimate0/` :
  - `data.csv` : estimations filtrées de la trajectoire (state estimation)
  - `sensor.yaml` : calibration associée
- `vicon0/` :
  - `data.csv` : pose 6D ground truth (Vicon)
  - `sensor.yaml` : calibration
- `body.yaml` : informations additionnelles sur la plateforme utilisée

==== Utilisation dans le projet
Points forts du dataset :
- Ground truth riche : permet une évaluation quantitative précise de :
    - la trajectoire estimée par le SLAM (vs. Vicon)
    - la géométrie reconstruite (vs. pointcloud 3D)
- Séquence vidéo adaptée :
    - environnement intérieur avec objets et structure 3D exploitable
    - contraintes proches de celles de la navigation autonome visée par le projet
- Calibrations complètes : facilite l'intégration et l'évaluation des résultats.

Limitations :
- Images monochromes :
  - limite la qualité des détections YOLO (modèles généralement entraînés sur des images RGB).
  - nécessite une adaptation éventuelle du pipeline de détection (retraining ou prétraitement).

Stratégie d'utilisation :
- Seul les images de la caméra cam0 seront utilisé en mode monoculaire comme source principale pour le module SLAM et le module YOLO.
- Les données Vicon (pose ground truth) serviront à évaluer la trajectoire estimée par le SLAM.
- Le nuage de points pointcloud0 servira comme référence pour évaluer la qualité de la reconstruction géométrique.