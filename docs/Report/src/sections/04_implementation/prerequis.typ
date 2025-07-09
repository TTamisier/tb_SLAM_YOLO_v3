== Prérequis logiciels et environnement d'exécution
Cette section présente les bibliothèques, outils et configurations nécessaires à l'exécution du système développé dans le cadre de ce projet. L'objectif est de garantir la reproductibilité du pipeline SLAM + YOLO, ainsi que la compatibilité avec les différents modules (frontend, backend, visualisation, export).

=== Environnement 
Le système a été développé et testé dans l'environnement suivant :
- Langage : Python 3.10.8
- Système d'exploitation : Ubuntu 24.04 LTS via WSL2
- Architecture : x86_64, CPU multi-core

=== Dépendances principales
Le projet utilise les bibliothèques suivantes :
#figure(
table(
  columns: (auto, auto),
  inset: 7pt,
  table.header(
    [Nom], [Rôle]
  ),
  [`OpenCV`], [Traitement d'image, extraction de features ORB],
  [`Ultralytics`], [Détection d'objets avec YOLOv11],
  [`g2o`], [Optimisation du graphe (bundle adjustment)],
  [`Open3D`], [Export et visualisation de nuages de points],
))

=== Installation de `g2o`
Dans le cadre de cette application, `g2o` est installé via Conda, ce qui simplifie la gestion de l’environnement. Toutefois, cette version Python est partielle : certaines classes et types de solveurs disponibles dans la version C++ ne sont pas exposés en Python ou présentent des comportements différents.

Pour assurer la compatibilité avec l’optimisation backend (bundle adjustment), plusieurs modifications ont été apportées au code :

#figure(
  ```python
  # Substitution de classes non supportées dans la version conda
  solver = g2o.BlockSolverSE3(g2o.LinearSolverCholmodSE3())
  # devient
  solver = g2o.BlockSolverSE3(g2o.LinearSolverDenseSE3())

  v_se3 = g2o.VertexSE3()
  # devient
  v_se3 = g2o.VertexSE3Expmap()

  v_xyz = g2o.VertexSBAPointXYZ()
  # devient
  v_xyz = g2o.VertexPointXYZ()
  ```,
  kind: "code",
  supplement: [code],
  caption: [Méthodes à remplacer dans le bundle adjustement pour pouvoir utiliser la version de `g2o` disponible avec Conda]
)

Ces changements permettent à l'optimiseur de fonctionner correctement dans un environnement Python sans nécessiter de compilation manuelle. Néanmoins, cela limite l'accès à certains solveurs plus performants ou adaptés à des graphes très larges

Il est théoriquement possible de conserver les classes d'origine en compilant g2o soi-même, mais cette démarche a soulevé plusieurs incompatibilités et erreurs de linking dans l'environnement utilisé ici. Pour cette raison, la solution conda + adaptation du code a été privilégiée