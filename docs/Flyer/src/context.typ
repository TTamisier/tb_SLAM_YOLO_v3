Ce projet de bachelor, réalisé à la demande des instituts iCoSys et iSIS de la HEIA-FR, s'inscrit dans le domaine de la navigation autonome en environnement inconnu. Il vise à concevoir un système capable de se repérer et d'interpréter son environnement uniquement à partir d'un flux vidéo monoculaire, typique d'une caméra embarquée. Pour cela, deux technologies de vision artificielle sont exploitées : SLAM (Simultaneous Localization and Mapping), qui permet de reconstruire une carte 3D tout en localisant l'agent mobile dans cette carte, et YOLO (You Only Look Once), un algorithme de détection d'objets en temps réel. Le couplage de ces deux approches vise à produire une carte 3D enrichie d'annotations sémantiques, ouvrant la voie à une navigation autonome fondée sur la reconnaissance des objets. 

#figure(
  image("lib/diagram_v2.png"),
  caption: [Pipeline simplifiée du projet]
)