== Analyse de SLAM

=== Qu'est que SLAM ?
SLAM est un acronyme qui veut dire *Simultaneous Localization And Mapping*. Ce terme est utilisé pour désigner des algorithmes et le problèmes que ces derniers essaient de résoudre. 



Le SLAM peut être décrit par deux questions :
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
Pour résoudre ce problèmes, on utilise des capteurs (Lidar, caméra, etc.) pour prendre des mesures de l'environnement qui entoure l'agent mobile . Ceci à pour but d'estimer en continu la position de l'agent et construire une représentation (carte) de l'environnement. 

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
  caption: [Exemple d'output d'un vSLAM où on peut voir la trajectoire de la machine et le nuage de point de la reconstruction 3D]
)

=== Comment fonctionne le vSLAM ?
- On veut trouver la trajectoire d'un agent mobile dans un environnement et cartographier l'environnement de l'agent mobile
- Pour ça on utilise une séquence d'images
- Il y a deux catégories d'algorithmes qui composent un vSLAM:
  1. Les algorithmes *frontend* : Ces algorithmes servent à estimer la position de l'agent mobile et l'environnement 3D
  2. Les algorithmes *backend* : Ces algorithmes s'occupent de l'optimization du  mapping et de la position calculé dans les algorithmes frontend

#figure(
  image("../../img/vSLAM_structure.jpg"),
  caption: [Représentation haut niveau des algorithmes fondamentaux d'un vSLAM.]
)

=== Les algorithmes frontend
Les principaux algorithmes frontend sont:

*Feature Extraction* : Dans cet algorithme, on cherche à trouver et extraire les points de référence de l'image $I_n$ et $I_(n+1)$. L'implémentation couramment utilisée est ORB. Ce dernier va évaluer les voisins de chaque pixels et si les voisins sont différents (c.à.d. que leur luminosité est différentes) alors on va considérer que le pixel en question est un coin.

#figure(
  image("../../img/orb.png", width: 75%),
  caption:  [Illustration des pixels utilisé par ORB pour savoir si un point est un point caractéristique ou non]
)

#figure(
  ```python
 import cv2

 image = cv2.imread("img/new-york-city-streets.jpg")

 scale_percent = 60 # percent of original size
 width = int(image.shape[1] * scale_percent / 100)
 height = int(image.shape[0] * scale_percent / 100)
 dim = (width, height)

  # resize image
  resized = cv2.resize(image, dim, interpolation = cv2.INTER_AREA)
 
  # Initialize the ORB detector with n keypoints
  orb = cv2.ORB_create(nfeatures=1000)
 
  # Detect keypoints and compute descriptors
  keypoints, descriptors = orb.detectAndCompute(resized, None)
  ```, 
  caption: [Exemple d'implémentation de feature extraction sur une image]
)

#figure(
  image("../../img/image_with_keypoints.jpg", width: 80%),
  caption: [Représentation de `keypoints` détectés sur une image]
)

*Feature Matching* : Dans cet algorithme, on va faire correspondre les points de référence trouvés dans la partie _feature extraction_. Pour trouver quel feature de l'image 1 correspond à quel feature de l'image 2, on va calculer la somme des différence au carré (sum of squared differences, SSD) et garder les deux meilleurs  résultats. La correspondance de ces deux features permet de déduire la rotation et le déplacement de la caméra.

#figure(
  ```python
  import cv2

  image1 = cv2.imread("img/img_seq_1.png")
  image2 = cv2.imread("img/img_seq_2.png")

  orb = cv2.ORB_create(nfeatures=1000)

  keypoints1, descriptors1 = orb.detectAndCompute(image1, None)
  keypoints2, descriptors2 = orb.detectAndCompute(image2, None)

  bf = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)

  # Match descriptors between frame I and frame I+1
  matches = bf.match(descriptors1, descriptors2)

  # Sort matches by distance (best matches first)
  matches = sorted(matches, key=lambda x: x.distance)

  print("nb of matches : ", len(matches))
 
  # Draw the matches
  matched_image = cv2.drawMatches(image1, keypoints1, image2, keypoints2, matches[:100], None, flags=cv2.DrawMatchesFlags_NOT_DRAW_SINGLE_POINTS)
  ```,
  caption: [Exemple d'implémentation du feature matching entre deux images issues d'un flux vidéo]
)

#figure(
  image("../../img/feature_matching.png", width: 60%),
  caption: [Exemple de feature matching sur deux images issues d'un flux vidéo]
)

*Pose Estimation* : Il s'agit du calcul de la position relative de la camera entre deux images. Pour ceci, on utilise la géométrie épipolaire qui permet de décrire la relation entre deux vue de caméra dans le même espace 3D @geometrie_epipolaire.

*Triangulation* : Étant donné qu'il n'est pas possible d'extraire la  profondeur à partir d'une seule image, on utilise la triangulation. C'est-à-dire qu'on va déduire position 3D d'un point en fonction de son emplacement sur deux images et de la positions des deux caméras.

#figure(
  image("../../img/Mountain_height_by_triangulation.svg.png", width: 70%),
  caption: [Représentation graphique de triangulation]
)

*Local Mapping* : Cet algorithme est celui qui va mettre à jour la représentation de l'environnement en fonction des nouvelles données reçues

==== Les algorithmes backend
Les algorithmes backend fondamentaux sont:

*Bundle Adjustment* : Cet algorithme est une technique clé du SLAM. Il sert à affiner les positions des points 3D et les poses des caméras. IL va viser a diminuer les différences entre les points qui apparaissent sur différentes images. La différence est appelée _reprojection error_ et le but est de le réduire autant que possible afin d'améliorer la précision de la carte 3D.

#figure(
  image("../../img/computation_3d_point2.png"),
  caption: [Illustration de Bundle Adjustement sur un point présent dans quatre images différentes]
)

*Loop Closure Detection* : Cet algorithme est l'un des plus important du SLAM. Son but est de détecter quand l'agent mobile se retrouve à une position par où il est déjà passé et donc fermer la boucle. Ceci est crucial car le cumul d'erreur de détection peut faussé la représentation de l'environnement au fil du temps.

#figure(
  grid(
    columns: (auto, auto),
    image("../../img/loop_open.png"),
    image("../../img/loop_closed.png"),
  ),
  caption: [ Représentation graphique du résultat de l'algorithme `Loop Closure Detection`. A gauche, la carte tel que l'agent mobile l'a détecté. A droite, la carte après le `Loop Closure`]
)

*Pose Graph Optimization* : Cet algorithme a comme objectif d'affiner les positions de la caméra de l'agent mobile au fil du temps. Ceci permet d'assurer un cohérence globale dans la carte générée en réduisant au maximum les dérive significative durant le mappage.

=== Les implémentations de SLAM existantes
Une implémentation d'un algorithme de zéro n'étant pas dans le scope du projet, nous allons nous intéresser à des implémentations déjà existantes. Nous cherchons donc des algorithmes vSLAM utilisant une caméra monoculaire RGB pouvant traiter un flux vidéo en temps réel. Voici une liste des algorithmes intéressants qui répondent à ces critères : 
1. *SLAM3R* : Algorithme de SLAM monoculaire dense en temps réel. Fournit une
 reconstruction 3D continue de l'environnement sans dépendre d'un capteur de
 profondeur. @paper_slam3r
2. *MAST3R* : Algorithme de SLAM monoculaire dense en temps réel intégrant des
 priors (modèles ou structures 3D préalables) pour améliorer la stabilité et la fidélité de la reconstruction. @paper_mast3r_slam
3. *ORB-SLAM3* : Référence majeure dans le domaine. Supporte plusieurs modalités
 (mono/stéréo/RGB-D), offre une excellente robustesse, et est utilisé dans de
 nombreux projets de recherche et industriels. @paper_orb-slam3
4. *PL-SLAM* : Variante orientée vers les environnements faiblement texturés,
 combinant détection de points et de lignes pour améliorer la robustesse visuelle. @repo_pl-slam
5. *pySLAM* : Implémentation légère en Python, principalement pédagogique. Peu adaptée à une intégration en production, mais utile pour expérimenter et comprendre les principes de base du SLAM. @repo_pyslam