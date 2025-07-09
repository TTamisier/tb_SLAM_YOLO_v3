= Objectifs
Cette section présente les objectifs que le projet cherche à atteindre.


== Objectif principal : Intégration de SLAM et YOLO pour la reconstruction d'un environnement 3D annoté
En premier lieu, nous nous concentrons sur le fonctionnement des différentes technologie (SLAM et YOLO) au sein d'un même système. Le but est l'extraction d'un maximum d'informations sur l'environnement dans lequel se trouve l'agent mobile. 

L'objectif principal est donc de développer le prototype d'un logiciel qui produit un environnement 3D à partir d'un flux vidéo et d'y intégrer le positionnement des objets détectés. Les métriques mesurées dans cet objectif sont la précision géométrique de la reconstruction et la précision du positionnement des objets dans la scène. 

L'environnement étant en intérieur, ceci sera évalué par une *erreur absolue moyenne inférieure ou égale à 10 centimètres*. Cette valeur se base sur les résultats obtenus par le modèle SLAM "SLAM3R" @paper_slam3r.

*Livrables* : 
- Prototype fonctionnel sur un scénario prédéfini exportant une description textuelle et visuelle de la carte 3D annotée 


== Objectif secondaire 1 : Ajout d'un prompt pour détection de points d'intérêt précis dans l'environnement 3D
Dans un deuxième temps, nous nous concentrons sur l'extraction d'informations d'un objet spécifique dans l'environnement. Cet objet est spécifié par l'utilisateur au moyen d'un prompt textuel.

L'objectif est donc d'étendre le prototype de l'objectif précédent pour lui permettre de cibler un objet précis dans l'environnement grâce à un prompt textuel à l'aide d'algorithmes tel que Yolo-World. La métrique mesurée dans cet objectif est la détection de l'objet visé, c.à.d. *la capacité du système à identifier correctement l'objet correspondant au prompt*.

*Livrables* :
- Prototype fonctionnel sur un scénario prédéfini exportant une description textuelle et visuelle de la carte 3D avec une annotation pour l'objet ciblé. 


== Objectif secondaire 2 : Visualisation finale avec un algorithme de Gaussian Splatting
Pour finir, nous nous intéressons à la façons de visualiser la carte 3D générée. Pour ceci nous explorons la possibilité d'utiliser un algorithme de Gaussian Splatting pour visualiser l'output de notre système. Cette technique permet de produire un rendu plus réaliste, dense et potentiellement plus fluide qu'un nuage de points traditionnel.

L'objectif est avant tout expérimental et démonstratif : il s'agit d'évaluer l'intérêt de cette approche pour représenter visuellement l'environnement reconstruit, enrichi par les annotations sémantiques issues de la détection d'objets.

*Livrable* :
- Prototype fonctionnel intégrant un algorithme de Gaussian Splatting pour la visualisation de la scène reconstruite en 3D.