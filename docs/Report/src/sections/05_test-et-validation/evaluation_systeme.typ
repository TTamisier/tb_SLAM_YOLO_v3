== Évaluation du système
Dans cette section, nous parlons des manières d'évaluer ce projet. En effet, par manque de temps, l'évaluation quantitative fixée dans le cahier des charges n'a pas pu être réalisée. Nous allons donc explorer d'autres approches qui peuvent être plus intéressantes par rapport aux découvertes faites pendant ce travail.

=== Évaluation géométrique (piste initiale)

Une première approche d'évaluation du système repose sur la comparaison de la reconstruction 3D obtenue avec une ground truth. Cette méthode s'appuie sur les données de référence fournies par le dataset EUROC, qui propose à la fois des trajectoires de caméra précises et un nuage de points 3D de l'environnement (via scanner laser Leica MS50).

Un premier script d'évaluation a été mis en place dans le but d'évaluer la distance entre les deux nuages de points. Les points générés par le système sont alignés et mis à l'échelle des points de la ground truth. Ensuite, on compare la distance entre les points (@gt_output_comparison). 

#figure(
  image("../../img/export_2.png"),
  caption: [Comparaison visuelle du scan du ground truth avec le output du système]
) <gt_output_comparison>

La mesure de distance entre les deux nuages de points nous donne une erreur moyenne. Dans notre cas, l'erreur moyenne est : 

#figure(
  ```
  Erreur moyenne : 0.5554
  ```
)

On peut donc constater que l'objectif d'avoir une erreur moyenne inférieure à 10cm n'a pas été atteint. Cependant, ceci reste une évaluation rudimentaire et non complète. De plus, les diverses améliorations possibles rendent très prometteur le fait d'avoir une meilleure précision dans le futur.

=== Complémentarité fonctionnelle de SLAM et YOLO

Une piste pertinente consiste à évaluer le système au travers de la complémentarité fonctionnelle entre les deux modules. En effet, le couplage entre SLAM et YOLO ne sert pas uniquement à créer une carte 3D et une liste d'objets détectés, mais peut faire émerger des fonctionnalités nouvelles grâce à leur interaction.

Plusieurs éléments viennent illustrer cette complémentarité :

- *Guidage de la reconstruction par l'information sémantique* :
  La présence de bounding boxes dans l'image peut être utilisée pour prioriser certaines régions lors de la triangulation ou de l'ajustement du nombre de points caractérisiques qu'on extrait. Cela permettrait, à terme, d'obtenir une reconstruction plus dense ou plus précise dans les zones jugées "intéressantes" (ex. : objets détectés avec forte confiance).

- *Filtrage des éléments dynamiques par YOLO* :
  Un des défis classiques du SLAM est la gestion des objets en mouvement, qui peuvent perturber la localisation ou fausser la carte. Le module YOLO, en détectant des classes potentiellement dynamiques (ex. : personnes, véhicules), pourrait signaler au SLAM les régions à exclure de la reconstruction. Une stratégie d'élimination ou de pondération des keypoints dans ces zones pourrait ainsi être envisagée pour améliorer la robustesse du système dans des environnements réels.

===  Autres pistes d'évaluation

En prenant tout ceci en compte, on pourra envisager des évaluations plus appropriées telles que :

- *Densité conditionnelle de reconstruction* : mesurer la densité de points 3D reconstruits dans les zones contenant des objets détectés par YOLO, comparée au reste de la scène. Cela permettrait de quantifier si la détection influence effectivement le comportement du SLAM (ex. : concentration de keypoints autour d'objets d'intérêt).

- *Robustesse face aux objets dynamiques* : évaluer la stabilité de la reconstruction ou la continuité de la trajectoire estimée lorsque des objets mobiles sont présents dans la scène. Il serait pertinent de tester des séquences avec et sans filtrage des zones dynamiques basé sur les classes YOLO.

- *Utilité sémantique pour la navigation* : simuler ou scénariser une tâche de navigation où l'agent doit se localiser ou se déplacer vers un objet donné (ex. : chaise, écran). L'évaluation porterait alors sur la capacité du système à localiser cet objet dans l'espace 3D, indépendamment de la précision géométrique absolue.

- *Qualité de l'annotation 3D* : mesurer la cohérence des labels attribués aux points 3D. Par exemple, un label dominant devrait se maintenir sur plusieurs frames et être cohérent spatialement. Une métrique simple pourrait être le taux de majorité des labels (majority label ratio) pour chaque cluster d'objets.

- *Analyse qualitative* : visualiser la carte 3D annotée pour observer l'organisation des points et des labels. Même sans mesure formelle, cette étape permet de détecter des incohérences, des zones floues ou des artefacts (objets mal localisés, labels erratiques, etc.).

Ces pistes ne nécessitent pas nécessairement une ground truth complète, mais exploitent les spécificités du système couplé pour mettre en évidence ses apports ou ses limites dans des contextes d'usage réalistes.

== Conclusion de l'évaluation
Ce que nous pouvons retenir est que : 
- Actuellement, nous avons une erreur de précision moyenne de *50cm*
- Le projet a encore beaucoup de potentiel pour être amélioré
- Il peut être intéressant d'évaluer la complémentarité des modules SLAM et YOLO, au lieu de mesurer simplement la précision