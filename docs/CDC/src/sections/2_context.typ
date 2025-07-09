= Contexte <sec_context>
/* De qui ça vient et à quoi ça sert */
Ce projet est à l'initiative des instituts de recherche iCoSys et iSIS de la HEIA-FR. Il s'inscrit dans le domaine de la navigation autonome pour des machines telles que des robots ou des drones, avec des applications potentielles en robotique industrielle, en contrôle de qualité automatisé, en navigation assistée pour véhicules, ou encore dans l'aide à la mobilité pour personnes malvoyantes.

/* L'objectif du projet */
Le projet a pour objectif de créer une reconstruction 3D d'un environnement et d'y identifier des objets à partir d'un flux vidéo. Ceci aurait pour but de permettre à des machines de naviguer dans un environnement inconnu. La reconstruction 3D et l'identification reposent sur deux technologies principales : 
- *SLAM (Simultaneous Localization and Mapping)* : Un algorithme qui permet à une machine de cartographier l'environnement à partir d'une caméra et de se localiser dans cette carte
- *YOLO* : Une technologie de vision par ordinateur qui permet la détection d'objets dans l'image

/* comment on va faire */
Dans le contexte de ce projet, nous utilisons un flux vidéo issu d'une caméra monoculaire, par exemple celle d'un smartphone, pour reconstruire une carte 3D de l'environnement tout en identifiant les objets présents sur chaque image. Nous aurions donc une carte de l'environnement enrichie d'annotations sémantiques qui permettrait au robot de connaître sa position dans l'espace ou relative à un objet (@project_pipeline). 
#figure(
  image("../img/diagram_v2.png"),
  caption: [Pipeline de traitement du flux vidéo pour la reconstruction en 3D de l'environnement avec détection d'objets]
) <project_pipeline>
