== Contexte
Ce projet vient des instituts *iCoSys* et *iSIS* de la Haute École d'Ingénierie et d'Architecture de Fribourg. Dans ce projet, nous nous intéressons au domaine de la navigation autonome, et plus précisément au fait de permettre à une machine (robot ou drone) de *se déplacer de manière autonome dans un environnement inconnu, sans carte préalable*.

Un des principaux défis de la navigation autonome réside dans la capacité de la machine à se localiser et à comprendre son environnement. Pour cela, le projet repose sur deux technologies complémentaires :
- *SLAM* (Simultaneous Localization and Mapping) : permet de reconstruire une carte 3D de l'environnement à partir d'un flux vidéo et de localiser l'agent mobile dans cette carte.
- *YOLO* (You Only Look Once) : permet de détecter et classifier les objets présents dans les images du flux vidéo.

L'objectif principal est de coupler ces deux approches afin de produire une carte 3D enrichie d'annotations sémantiques, c'est-à-dire une représentation spatiale dans laquelle chaque point 3D peut être associé à une catégorie d'objet détectée dans les images (@context_pipeline_img).

Le système repose exclusivement sur un flux vidéo monoculaire, typiquement issu d'une caméra embarquée, ce qui constitue une contrainte forte pour la reconstruction 3D (notamment en ce qui concerne la profondeur). 

Enfin, le projet vise aussi à évaluer la complémentarité des modules : jusqu'à quel point la détection d'objets améliore la compréhension de la scène, et comment l'intégration des annotations dans la carte 3D peut enrichir la navigation autonome

#figure(
  image("../../../../CDC/src/img/diagram_v2.png"),
  caption: [Pipeline de traitement du flux vidéo pour la reconstruction en 3D de l'environnement avec détection d'objets]
) <context_pipeline_img>

== Contraintes

Les contraintes de ce projet sont les suivantes :
- *Utilisation de la technologie SLAM* : le système devra s'appuyer sur un algorithme de SLAM monoculaire pour reconstruire l'environnement 3D et localiser l'agent mobile.
- *Utilisation de la technologie YOLO* : la détection d'objets devra être réalisée à l'aide d'un modèle de type YOLO.
- *Couplage SLAM/YOLO* : l'annotation de la carte 3D nécessite la synchronisation des deux technologies, qui devront fonctionner sur les mêmes images en temps réel.