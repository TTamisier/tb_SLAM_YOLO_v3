Le système développé permet de générer une carte 3D annotée à partir d'un flux vidéo monoculaire, en combinant la reconstruction SLAM avec la détection d'objets YOLO. Les objets identifiés sont correctement associés à des points 3D dans la scène, et les résultats sont exportés sous différentes formes: 
- Nuage de points représentant l'environnement autour du robot
- Nuage de points représentant le déplacement du robot
- Fichier `json` dans lequel les points 3D sont associés à un objet

#figure(
  image("../../Report/src/img/export_2.png"),
  caption: [Visualisation du résultat final. En rouge, les points 3D généré par le système. En gris, la groundtruth du dataset utilisé]
)

La reconstruction spatiale est globalement cohérente, mais la précision obtenue reste inférieure à celle attendue. Des écarts visibles entre la scène générée et la réalité montrent que le système est encore sensible aux erreurs d'estimation et aux imprécisions de calibration. Malgré cela, le couplage entre détection et reconstruction fonctionne et pose les bases d'une navigation autonome sémantiquement enrichie.

#box(
  fill: luma(95%),
  inset: 8pt,
  radius: 4pt,
  stroke: none,
  text[Erreur moyenne lors de la reconstruction : *~ 55 cm*]
)
