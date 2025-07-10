== Validation du système 
Dans cette section, nous analysons les outputs des différentes parties du système pour mieux les comprendre et s'assurer qu'elles correspondent au résultat attendu. 

=== Validation des étapes du module SLAM
Nous nous intéressons d'abord à l'implémentation du module SLAM. 

==== Validation de l'étape `feature extraction`
Pour cette étape, la validation est principalement visuelle. On va extraire les points détectés et les superposer à l'image source (@val_extract_features). Ceci nous permet de vérifier si les points sont bel et bien sur des points caractéristiques de l'image, c'est-à-dire des coins, des endroits avec de grands changements de contrastes au niveau des bordures (@img_val_extract_features).

#figure(
  ```python
  extract_features(frame=frame, img=image)

  plt.imshow(cv2.cvtColor(image, cv2.COLOR_BGR2RGB))
  for pt1 in frame.pts:
      u1, v1 = denormalize(K, pt1)
      plt.scatter(u1, v1, c='lime', s=10)
  plt.axis('off')
  plt.show()
  ```,
  kind: "code",
  supplement: [code],
  caption: [Extrait du notebook de validation où la superposition des points et de l'image a lieu]
) <val_extract_features>

#figure(
  image("../../img/image_with_keypoints_2.png", width: 80%),
  caption: [Image du dataset avec ses points caractéristiques issus de la fonction `extract_features`]
) <img_val_extract_features>

On observe que la majorité des points détectés se situent sur des éléments structurés de l'image. Ces éléments sont propices à être retrouvés dans les frames suivantes, ce qui est essentiel pour le suivi temporel et la triangulation. Malgré quelques points détectés dans des zones plus homogènes, la distribution globale est satisfaisante.

Nous considérons donc cette étape comme validée.

==== Validation de l'étape `feature_matching`
Pour cette étape de l'algorithme, la validation est également principalement visuelle. Nous voulons nous assurer qu'entre deux images successives, les points caractéristiques soient les mêmes et correctement liés entre eux (@val_feature_matching). 


#figure(
  ```python
  bf = cv2.BFMatcher(cv2.NORM_HAMMING)
  matches = bf.knnMatch(frame_1.descriptors, frame_2.descriptors, k=2)
    good_matches = []
  for m, n in matches:
    if m.distance < 0.75 * n.distance:
      good_matches.append(m)

  matched_image = cv2.drawMatches(
    image_1, frame_1.keypoints,
    image_2, frame_2.keypoints,
    good_matches[:50], None,
    flags=cv2.DrawMatchesFlags_NOT_DRAW_SINGLE_POINTS
  )

  # Display the image with matches
  plt.figure(figsize=(20, 15))
  plt.imshow(cv2.cvtColor(matched_image, cv2.COLOR_BGR2RGB))
  plt.title('ORB Feature Matches between Frame I and Frame I+1')
  plt.axis('off')
  plt.show()
  ```,
  kind: "code",
  supplement: [code],
  caption: [Extrait du notebook de validation où la mise en lien des points des deux images a lieu]
) <val_feature_matching>

#figure(
  image("../../img/feature_matching_2.png"),
  caption: [Superposition des matches détectés entre deux images consécutives]
) <img_val_feature_matching>

En suivant chaque trait (@img_val_feature_matching), on peut voir que les points sont correctement liés d'une frame à une autre. Nous considérons donc cette étape comme validée.

==== Validation de l'étape `pose_estimation`
Pour la validation de cette étape, nous allons comparer les poses estimées par notre système aux poses "groundtruth" qui se trouvent dans le dataset. Nous comparons les distances entre chaque point et son point correspondant du dataset. 

Deux méthodes sont utilisées pour cette comparaison :
1. Un alignement spatial des deux trajectoires à l'aide de l'algorithme d'Umeyama. Cet algorithme estime une transformation rigide (rotation, translation, échelle) minimisant l'erreur entre les trajectoires (@val_pose_estimation).
2. Le calcul de l'erreur quadratique moyenne (RMSE) entre les poses alignées.

#figure(
  image("../../img/pose_estimation_validation_3.png", width: 75%),
  caption: [Comparaison des poses estimées et des poses de la ground truth dans l'espace 3D après alignement]
) <val_pose_estimation>

Cette visualisation correspond aux images 100 à 200 du dataset, période durant laquelle le drone est en vol actif.

La trajectoire estimée reste globalement centrée et compacte, avec une forte dispersion erratique. En particulier :
- Les oscillations rapides en z indiquent des erreurs importantes dans l'estimation de la profondeur,
- La trajectoire estimée semble centrée dans une zone plus restreinte que la vraie trajectoire,
- Malgré l'alignement spatial, la structure globale du mouvement ne correspond pas à la groundtruth, bien que les différences soient petites en termes d'échelle.

Ce comportement peut s'expliquer par les limitations du SLAM monoculaire :
- Absence de repère absolu de l'échelle,
- Mouvements rapides ou flous qui perturbent la détection de features,
- Accumulation d'erreurs sur plusieurs frames sans correction globale (pas de loop closure ici).

Pour compléter cette analyse, nous observons l'évolution des distances entre chaque paire de poses correspondantes (@val_pose_estimation_graph) :

#figure(
  image("../../img/pose_estimation_validation_4.png", width: 75%),
  caption: [Distance entre les positions estimées et réelles des caméras pour les 100 premières frames]
) <val_pose_estimation_graph>

La RMSE est de *0.0002 m*, ce qui est numériquement faible, mais cette valeur masque une réalité plus complexe : une *concentration d'erreurs faibles* sur certaines poses et *des pics localisés* sur d'autres. Le graphe montre notamment une forme en U, ce qui suggère que la trajectoire est globalement trop "contractée" autour d'un point central.

Cela peut indiquer que le système :
- parvient à estimer correctement des mouvements locaux,
- mais échoue à représenter une dynamique globale correcte sans contrainte supplémentaire (loop closure ou inertie).

==== Validation de l'étape `triangulation`
Pour évaluer la qualité de la triangulation, nous utilisons une méthode classique de validation basée sur la "reprojection des points 3D" (@val_triangulation).

Plus formellement, soit $upright(bold(X)) in RR^4$ un point triangulé en coordonnées homogènes, et soit $upright(bold(K))$ la matrice intrinsèque de la caméra. La projection d'un point 3D dans l'image s'exprime par :

$$$
upright(bold(x)) = upright(bold(K)) [upright(bold(R)) divides upright(bold(t))] tilde(upright(bold(X))) = upright(bold(M)) upright(bold(X)), quad "avec" quad upright(bold(M)) in RR^(3 times 4)
$$$

La coordonnée 2D projetée est alors donnée par la normalisation homogène :

$$$
upright(bold(x)) = (x_x /x_z, x_y /x_z)
$$$

Nous comparons ensuite cette position projetée à la position 2D initiale extraite de l'image, et mesurons la distance de reprojection en pixels.

#figure(
  ```python
  pts4d = triangulate(idx1=idx1, idx2=idx2, frame_1=frame_1, 
                      frame_2=frame_2, mapp=mapp)

  Rt = Rt[:3, :]  # (3x4)
  M = K @ Rt      # (3x4)

  # Projeter tous les points : (N, 4) @ (4, 3).T = (N, 3)
  pts2d_homog = (M @ pts4d.T).T  # (N, 3)

  # Normalisation : on divise les deux premières colonnes par la troisième
  pts2d = pts2d_homog[:, :2] / pts2d_homog[:, 2, np.newaxis]  # (N, 2)
  distances = []

  for i in range(len(pts2d)):
      original_pt = denormalize(K, frame_1.pts[idx1[i]])
      distances.append(np.linalg.norm(original_pt - pts2d[i]))

  print(f"Median distance : {np.median(distances):.4f} pixels")
  print(f"Mean distance: {np.mean(distances):.2f}px")
  ```,
  kind: "code",
  supplement: [code],
  caption: [Code de validation de la triangulation via reprojection des points 3D]
) <val_triangulation>

Nous obtenons : 

#figure(
```
Median distance : 2.2767 pixels
Mean distance: 2.28px
```
)

Ces valeurs sont encourageantes, indiquant que les points 3D triangulés se reprojettent avec une erreur moyenne d'environ *2.28 pixels* par rapport à leur observation originale. Pour mieux comprendre la distribution des erreurs, observons la courbe suivante (@img_val_triangulation) :


#figure(
  image("../../img/triangulation_reprojection.png"),
  caption: [Erreur de reprojection (en pixels) pour chaque point triangulé]
) <img_val_triangulation>

Le graphe montre que la majorité des erreurs se situent entre *1* et *6* pixels, sans présence d'outliers majeurs. Cette dispersion reste raisonnable pour un système monoculaire. On en déduit que la triangulation est globalement fiable, bien qu'elle pourrait encore être améliorée par un raffinement backend (e.g., bundle adjustment sur un plus grand nombre de frames).

==== Validation de l'étape `bundle_adjustment`
Pour valider l'étape du bundle adjustement, nous comparons la qualité de la reprojection des points 3D après l'optimisation BA, en utilisant exactement la même méthode que précédemment :
- Reprojection des points 3D optimisés à l'aide de la matrice de projection $M = K [R divides t]$
- Calcul de la distance euclidienne (en pixels) entre chaque point projeté et son observation 2D d'origine
- Analyse statistique de ces distances

Les résultats obtenus sont les suivants :
#figure(
  ```
  Median distance: 3.26px
  Mean distance: 13.36px
  ```
)

Ces valeurs montrent que l'erreur moyenne de reprojection a augmenté par rapport à l'étape de triangulation initiale, ce qui peut sembler contre-intuitif. Cela s'explique par le fait que le bundle adjustment cherche à réduire globalement l'erreur sur toutes les vues, parfois au détriment de la première vue de référence utilisée dans la validation. De plus, il peut réajuster certains points mal triangulés, ce qui génère ponctuellement de très grandes erreurs.

Ce comportement est confirmé par la visualisation ci-dessous (@img_val_ba) :
#figure(
  image("../../img/bundle_adjustment_reprojection.png", width: 85%),
  caption: [Erreur de reprojection des points 3D après bundle adjustment]
) <img_val_ba>

On observe que la majorité des points ont une erreur inférieure à 5 pixels, mais quelques points présentent des erreurs très élevées (jusqu'à plus de 175 px), indiquant la présence de grands outliers. Cela suggère que certaines associations point-image sont incorrectes ou mal conditionnées.

=== Validation du module YOLO et du couplage
Malheureusement, par manque de temps, aucune validation rigoureuse n'a pu être réalisée sur cette partie du système. Ni la précision de détection de YOLO, ni la cohérence du couplage entre objets détectés et points 3D n'ont été évaluées de manière quantitative.

==== Pistes pour une validation future
Malgré le manque d'implémentation de validation, voilà certaines pistes qui peuvent être explorées pour la validation : 
- Détection seule : évaluer la précision de YOLO sur un dataset annoté ou via inspection visuelle des bounding boxes.
- Couplage SLAM/YOLO : vérifier que les points 3D associés à une détection restent dans la bounding box une fois projetés.
- Consistance spatiale : les points d'un même objet détecté devraient former un cluster cohérent dans la carte 3D.