= Contraintes
/*
ça c'est plutot les contraintes :
Ce projet vise à combiner les technologies SLAM et YOLO afin de produire une carte 3D annotée d'un environnement, à partir d'un simple flux vidéo monoculaire. Le projet est séparé en deux objectifs ou "use-cases" : */

Les contraintes de ce projet sont les suivantes :
- *Utilisation de la technologie SLAM* : le système devra s'appuyer sur un algorithme de SLAM monoculaire pour reconstruire l'environnement 3D et localiser l'agent mobile.
- *Utilisation de la technologie YOLO* : la détection d'objets devra être réalisée à l'aide d'un modèle de type YOLO.
- *Couplage SLAM/YOLO* : l'annotation de la carte 3D nécessite la synchronisation des deux technologies, qui devront fonctionner sur les mêmes images en temps réel.