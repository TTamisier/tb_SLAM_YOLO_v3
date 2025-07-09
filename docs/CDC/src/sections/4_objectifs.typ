= Objectifs
Cette section présente les objectifs du projet. Les objectifs dits principaux correspondent aux éléments indispensables à réaliser avant la fin du travail de bachelor. Les objectifs secondaires, quant à eux, sont optionnels : ils ne seront abordés que si le temps et l'avancement du projet le permettent.

== Objectif principal : Intégration de SLAM et YOLO pour la reconstruction d'un environnement 3D annoté
Dans ce premier objectif, nous nous concentrons sur le fonctionnement des différentes technologie (SLAM et YOLO) au sein d'un même système. Le but est l'extraction d'un maximum d'informations sur l'environnement dans lequel se trouve l'agent mobile. 

L'objectif principal est donc de développer le prototype d'un logiciel qui produit un environnement 3D à partir d'un flux vidéo et d'y intégrer le positionnement des objets détectés. Les métriques mesurées dans cet objectif sont la précision géométrique de la reconstruction et la précision du positionnement des objets dans la scène. 

L'environnement étant en intérieur, ceci sera évalué par une *erreur absolue moyenne inférieure ou égale à 10 centimètres*. Cette valeur se base sur les résultats obtenus par le modèle SLAM "SLAM3R" @slam3r_arxiv.

*Livrables* : 
- Prototype fonctionnel sur un scénario prédéfini exportant une description textuelle et visuelle de la carte 3D annotée 


== Objectif secondaire 1 : Ajout d'un prompt pour détection de points d'intérêt précis dans l'environnement 3D
Dans cet objectif, nous nous concentrons sur l'extraction d'informations d'un objet spécifique dans l'environnement. Cet objet est spécifié par l'utilisateur au moyen d'un prompt textuel.

L'objectif est donc d'étendre le prototype de l'objectif précédent pour lui permettre de cibler un objet précis dans l'environnement grâce à un prompt textuel à l'aide d'algorithmes tel que Yolo-World. La métrique mesurée dans cet objectif est la détection de l'objet visé, c.à.d. *la capacité du système à identifier correctement l'objet correspondant au prompt*.

*Livrables* :
- Prototype fonctionnel sur un scénario prédéfini exportant une description textuelle et visuelle de la carte 3D avec une annotation pour l'objet ciblé. 


== Objectif secondaire 2 : Visualisation finale avec un algorithme de Gaussian Splatting
Dans cet objectif, un algorithme de Gaussian Splatting est implémenté pour la visualisation des résultats de la reconstruction 3D obtenue par le système SLAM. Cette technique récente permet de produire un rendu plus réaliste, dense et potentiellement plus fluide qu'un nuage de points traditionnel, tout en conservant une bonne performance de rendu.

L'objectif est avant tout expérimental et démonstratif : il s'agit d'évaluer l'intérêt de cette approche pour représenter visuellement l'environnement reconstruit, enrichi par les annotations sémantiques issues de la détection d'objets.

*Livrable* :
- Prototype fonctionnel intégrant un algorithme de Gaussian Splatting pour la visualisation de la scène reconstruite en 3D.