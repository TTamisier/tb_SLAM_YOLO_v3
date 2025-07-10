== Couplage des modules SLAM et YOLO
Après avoir réalisé la détection d'objet et triangulé les points issus du SLAM, nous nous intéressons à l'étape qui vise à lier ces deux modules. Cette étape vise donc à lier les objets 2D détectés aux points 3D reconstruits par le SLAM. Nous voulons associer un ou plusieurs labels sémantiques (ex. : " Chaise ", " table ") aux points 3D qui se projettent dans les boîtes englobantes détectées par YOLO. 

Cette association nous permet ensuite de produire une carte 3D annotée, dans laquelle les objets ne sont pas seulement représentés géométriquement, mais aussi identifiés par leur type.

#figure(
  ```python
  def assign_objects_to_points(frame):
    # Check if frame has keypoints for association
    if frame.keypoints is not None:
        for idx, kp in enumerate(frame.keypoints):
            # Extract keypoint coordinates
            if hasattr(kp, 'pt'):
                x, y = kp.pt
            else:
                x, y = kp[0], kp[1]
            # Check each detected object for point containment
            for det in frame.bboxes:
                # Associate point with object if point is inside bounding box
                if point_in_bbox((x, y), det) and idx in frame.point_indices:
                    point = frame.point_indices[idx]
                    if det.class_id is not None:
                        # Add object label to point
                        point.labels.append(det.class_id)
                        # Associate point ID with detected object
                        if point.id not in det.associated_point_ids:
                            det.associated_point_ids.append(point.id)
  ```,
  kind: "code",
  supplement: [code],
  caption: [Association des objets détectés aux points 3D reconstruits via la projection 2D des keypoints.]
) <impl_associate_yolo_box>

#figure(
  ```python
  def point_in_bbox(point, bbox):
    # Check if point (x, y) is inside bounding box (x1, y1, x2, y2)
    x, y = point
    x1, y1, x2, y2 = bbox.bbox
    return x1 <= x <= x2 and y1 <= y <= y2
  ```,
  kind: "code",
  supplement: [code],
  caption: [fonction utilitaire permettant de savoir si un point est dans une bounding box ou non]
) <impl_function_pointinbox>

Le fonctionnement de cette étape se déroule comme suit :
1. Pour chaque keypoint détecté dans l'image, ses coordonnées en pixels sont comparées à l'ensemble des boîtes englobantes produites par YOLO (@impl_associate_yolo_box). 
2. Si un point se trouve à l'intérieur d'une boîte, il est considéré comme appartenant à l'objet détecté. Cette vérification est effectuée par un test d'inclusion dans les coordonnées de la boîte englobante  (@impl_function_pointinbox).
3. Une condition supplémentaire est vérifiée : le point 2D doit être associé à un point 3D (grâce à l'étape de triangulation). Si c'est le cas, on ajoute le label de l'objet détecté à la liste des labels du point 3D correspondant. Cela permet d'attribuer une ou plusieurs classes à un même point selon les frames dans lesquelles il est vu.
4. Enfin, l'ID du point 3D est ajouté à l'objet `DetectedObject`. Cela permet de regrouper ultérieurement tous les points associés à un même objet dans la scène reconstruite.

==== Visualisation
Pour visualiser le résultat, lors de l'export de la map 3D au format `.ply`, nous associons une couleur par label aux différents points (@impl_vis_color). 

#figure(
  ```python
  def get_color_from_label(label, saturation=0.65, lightness=0.5):
    """
    Generate a RGB color (0-1) from the label hash,
    using the HSL (Hue-Saturation-Lightness) space.
    """
    hash_val = int(hashlib.sha256(label.encode()).hexdigest(), 16)
    hue = (hash_val % 360) / 360.0  # hue angle (0-1)

    # Conversion HSL -> RGB
    r, g, b = colorsys.hls_to_rgb(hue, lightness, saturation)
    return r, g, b

    def create_point_cloud(positions, valid_points, suffix, timestamp):
      # [...]
      
      # Add colors according to the labels
      colors = []
      for p in valid_points:
          label = getattr(p, 'final_label', None)
          if label:
              r, g, b = get_color_from_label(str(label))
              color = [r, g, b]
          else:
              color = [0, 1, 0]  # green by default
          colors.append(color)
      pcd.colors = o3d.utility.Vector3dVector(np.array(colors))
      # [...]
  ```,
  kind: "code",
  supplement: [code],
  caption: [Extrait de l'implémentation de l'export montrant l'attribution d'une couleur par label détecté.]
) <impl_vis_color>

Dans un visualiseur comme *MeshLab*, les résultats apparaissent sous forme de nuages de points colorés (@example_output_from_system). Chaque couleur représente un objet détecté différent, les points qui sont verts (la couleur par défaut) désignent les points où aucun objet n'a été détecté ou les points où le score de confiance de la détection était trop faible.

#figure(
  image("../../img/export_with_labels.png", width: 75%),
  caption: [Exemple de visualisation du nuage de points annoté, colorisé selon les objets détectés.]
) <example_output_from_system>

Cette méthode d'annotation visuelle reste pour l'instant rudimentaire. Elle a pour objectif principal de fournir une première visualisation rapide et simple des résultats produits par le système. À terme, une solution plus complète est envisagée, incluant notamment l'affichage explicite des classes détectées ainsi qu'une exploration interactive de la carte (par exemple au sein d'un environnement comme Unity).

Par ailleurs, l'attribution des couleurs est elle aussi non optimale car elle repose sur un hachage du nom des classes. Cela garantit une certaine unicité mais ne permet ni contrôle visuel, ni cohérence sémantique : deux classes proches peuvent se voir attribuer des couleurs très similaires, ou au contraire radicalement différentes. Une amélioration possible consisterait à utiliser une palette de couleurs fixe, conçue pour maximiser la lisibilité.



