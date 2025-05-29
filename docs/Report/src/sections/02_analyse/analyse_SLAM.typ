== Analyse de SLAM

=== Qu'est que SLAM ?
SLAM est un acronyme qui veut dire *Simultaneous Localization And Mapping*. Ce terme est utilisé pour désigner des algorithmes et le problèmes que ces derniers essaient de résoudre. 



Le SLAM peut `être décrit par deux` questions :
- « À quoi ressemble mon environnement ? » : la cartographie est la représentation de l'environnement et l'interprétation des données fournies par les capteurs dans une représentation donnée.
- « Où suis-je ? » : la localisation est le problème de l'estimation de l'emplacement du robot par rapport à un plan.

Le SLAM est souvent considéré comme le paradoxe de la poule et de l'œuf : une carte est nécessaire pour définir la localisation, la localisation est nécessaire pour construire une carte

=== Le problème
Ce que les algorithmes SLAM cherchent à résoudre est: comment localiser une machine dans un environnement sans connaître l'environnement et comment connaître l'environnement sans connaître sa localisation ? 
Les algorithme consiste donc à estimer simultanément 
- la position d'un "agent mobile" (robot, drone, etc.)
- la carte de son environnement
Ceci est fait à partir de capteurs embarqués, sans que l'on aie connaissance au préalable d'aucun des deux points précédents.

=== Les algorithmes
Pour résoudre ce problèmes, on utilise des capteurs (Lidar, caméra, etc.) pour prendre des mesures de l'environnement qui entoure l'agent mobile . Ceci à pour but d'estimer en continu la position de l’agent et construire une représentation (carte) de l’environnement. 

Bien que les objectifs soient bien défini, y répondre n'est pas aussi simple qu'il n'y parait. Les différents capteurs de l'agent mobile introduisent des erreurs et des incohérences lors des mesures. Si, par exemple, une itération introduit des erreurs, alors la prochaine itération va se baser sur ces mesures faussées. Ces imprécisions vont se cumuler au fil du temps ce qui va distordre la carte générée. Ceci va impacter la capacité de l'agent à se localiser dans l'environnement avec précision. 

Pour compenser ces erreurs, plusieurs techniques sont utilisées comme : 
- La reconnaissances de "landmarks" déjà visité et l'adaption de la carte en fonction 
	- loop closure
	- Data association 

==== Loop closure
Un sous-problème classique du SLAM que les algorithmes doivent être en mesure de fixer est le "_loop closure_". Quand un agent revisite un lieu déjà parcouru, l'algorithme doit détecter cette boucle malgré les erreurs accumulées dans les estimations. Cette détection permet de **corriger les erreurs passées** et d'améliorer la cohérence globale de la carte

==== Data association
Il s'agit de faire correspondre une partie d'une image X avec une partie d'une image Y.

=== Le vSLAM
Le vSLAM utilise des images acquises par des caméras ou autre capteurs d'images. Les caméras utilisables sont des caméras simples dites monoculaires, des caméras à oeil composés (stéréo, multicaméras) et des caméras RGBD (caméra avec données de profondeur).

Les Caméras fournissent beaucoup d'information et on peut les utiliser pour faire de la *data association* c'est à dire détecter des points de repères ou des positions mesurées précédemment.

Le vSLAM avec une caméra monoculaire ajouter une difficulté supplémentaire : la détermination de la profondeur. Pour résoudre ce problème deux pistes s'offrent à nous :
- Placer des marqueurs connus dans l'environnement
- Fusionner les informations de la caméra avec des informations d'autres capteurs 

#figure(
  image("../../img/vSLAM_example.jpg", width: 70%),
  caption: ""
)

==== Comment trouver de la profondeur avec un SLAM monoculaire
#text(red, "TODO")