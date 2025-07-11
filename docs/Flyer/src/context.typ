Ce projet de bachelor, réalisé à la demande des instituts iCoSys et iSIS de la HEIA-FR, s'inscrit dans le domaine de la navigation autonome en environnement inconnu. Il vise à concevoir un système capable de se repérer et d'interpréter son environnement uniquement à partir d'un flux vidéo monoculaire. Pour cela, deux technologies sont exploitées : SLAM (Simultaneous Localization and Mapping), qui permet de reconstruire une carte 3D tout en localisant le robot dans cette carte, et YOLO (You Only Look Once), un algorithme de détection d'objets en temps réel.

#figure(
  image("lib/diagram_v2.png"),
  caption: [Pipeline simplifiée du projet]
) <fig_context>

Le couplage de ces deux approches vise à produire une carte 3D enrichie d'annotations sémantiques, pour permettre une navigation autonome basée sur la reconnaissance des objets (@fig_context). 