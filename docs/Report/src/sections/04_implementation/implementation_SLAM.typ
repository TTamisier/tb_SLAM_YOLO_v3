== Implémentation du module SLAM

=== Implémentation de l'étape `feature extraction` <section_implémentation_feature_extraction>
La première partie du module SLAM est l'extraction de features. En prenant en entrée une image, nous voulons recevoir en sortie des points caractéristiques de cette images. 

#figure(
  ```python
  def extract_features(img : np.ndarray, frame : Frame):
    # Initialize ORB feature detector
    orb = cv2.ORB_create()

    # Convert to grayscale for feature detection
    gray_img = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    # Detection
    pts = cv2.goodFeaturesToTrack(gray_img, 8000, qualityLevel=0.01, minDistance=10)

    if pts is None:
        return np.array([]), None

    # Convert corners to keypoints and compute ORB descriptors
    kps = [cv2.KeyPoint(f[0][0], f[0][1], 20) for f in pts]
    kps, desc = orb.compute(gray_img, kps)
    pts = np.array([(kp.pt[0], kp.pt[1]) for kp in kps])

    # Store features in frame and convert to normalized coordinates
    frame.keypoints = list(kps) if kps is not None else []
    frame.descriptors = desc
    frame.pts = np.dot(frame.Kinv, add_ones(pts).T).T[:, 0:2]

    return None
    ```,
    kind: "code",
    supplement: [code],
    caption: [Implémentation du code pour la détection de features]
)

Nous utilisons ORB, un détecteur de points clés standard dans l'industrie de vision ordinateur. Cet algorithme nous permet de trouver des point caractéristiques (keypoints). Ces derniers contiennent différentes informations qui peuvent être utiles lors du développement (@keypoint_content). 

#figure(
  ```python
  Keypoint angle: 	    181.68284606933594
  Keypoint class_id: 	  -1
  Keypoint octave: 	    0
  Keypoint pt: 		      (572.0, 31.0)
  Keypoint response: 	  0.00010481985373189673
  Keypoint size: 		    31.0
```,
  kind: "code",
  supplement: [code],
  caption: [Exemple d'un point caractéristique extrait d'une image]
) <keypoint_content>

En plus de ces caractéristiques des keypoints, l'algorithme nous retourne des descripteurs des points. Ce sont des vecteurs matrices qui permettent de distinguer et reconnaitres les keypoints entre eux. 


=== Implémentation de l'étape `feature matching`
Le but du `feature matching` est de faire correspondre les  points caractéristiques d'une image $n$ aux points caractéristiques d'une image $n+1$. Pour ce faire, on utilise leurs descripteurs, qui sont décrit dans la section @section_implémentation_feature_extraction. 

#figure(
  ```python
  def match_frames(f1 : Frame, f2: Frame) -> tuple:

    # Initialize brute-force matcher with Hamming distance
    bf = cv2.BFMatcher(cv2.NORM_HAMMING)
    matches = bf.knnMatch(f1.descriptors, f2.descriptors, k=2)

    ret = []
    idx1, idx2 = [], []
    for m, n in matches:
        # Apply Lowe's ratio test to filter good matches
        if m.distance < 0.75*n.distance:
            p1 = np.array(f1.pts[m.queryIdx])
            p2 = np.array(f2.pts[m.trainIdx])

            # Additional geometric constraint check
            if np.linalg.norm((p1-p2)) < 0.1:
                # Keep indices for triangulation
                idx1.append(m.queryIdx)
                idx2.append(m.trainIdx)
                ret.append((p1, p2))
                pass

    # Require minimum number of matches for pose estimation
    if len(ret) < 8:
        return None, None, None

    ret = np.array(ret)
    idx1 = np.array(idx1)
    idx2 = np.array(idx2)

    return ret, idx1, idx2
    ```,
    kind: "code",
    supplement: [code],
    caption: [Implémentation de la fonction pour faire correspondre les points caractéristiques]
)

La correspondance se fait à l'aide d'un algorithme de type "brute force" et cette correspondance nous retourne une liste de "matches" 

L'objectif est ensuite de récupérer la liste de points (`ret`) mais également de récupérer les indices des points qui ont été matché (`idx1` pour la frame 1 et `idx2` pour la frame 2). Ces dernier nous seront utiles lors des étapes suivantes.


=== Implémentation de l'étape `pose estimation`
L'étape `pose estimate` joue un rôle important dans notre système. Elle permet d'estimer le positionnement de la caméra à chaque image. Cette étape est absolument nécessaire pour l'étape suivante, la triangulation. 

Pour faire cette estimation, nous nous servons des points caractérisiques détectés entre l'image actuelle et la précédente. Grâce à ces deux set de points nous pouvons trouver une matrice $R t$ (Rotation translation) représentant la pose relative entre ces deux images. Cette estimation s'appuie sur la géométrie épipolaire. 

#figure(
  ```python
  def estimate_pose(matches: np.ndarray, idx1: np.ndarray, idx2: np.ndarray, K: np.ndarray, frame_1: Frame, frame_2: Frame, T_BS: np.ndarray) -> tuple :

    # Extract point pairs from matches
    pts1 = matches[:, 0]
    pts2 = matches[:, 1]

    # RANSAC to robustly estimate fundamental matrix
    model, inliers = ransac(
        (pts1, pts2),
        FundamentalMatrixTransform,
        min_samples=8,
        residual_threshold=0.01,
        max_trials=200
    )

    # Extract rotation and translation from fundamental matrix
    Rt = get_Rt(model.params)

    # Filter inlier matches
    idx1_inliers = idx1[inliers]
    idx2_inliers = idx2[inliers]

    # Compute camera pose relative to previous frame
    camera_pose = np.dot(Rt, frame_2.pose)
    # Transform to world coordinates using body-to-sensor transformation
    world_pose = transform_pose_to_world(camera_pose, T_BS)
    frame_1.pose = world_pose

    return idx1_inliers, idx2_inliers, Rt
    ```,

  kind: "code",
  supplement: [code],
    caption: [Implémentation du code pour l'estimation des poses]
)

L'exécution de la fonction se déroule comme suit : 
1. *Extraction des correspondances* : La fonction reçoit en entrée une liste de couples de points correspondants entre deux images successives, obtenus à l'étape précédente.
2. *Estimation robuste avec RANSAC* : Pour estimer la matrice fondamentale $F$, le code utilise la méthode `ransac` du module `skimage.measure`. Cette étape permet de sélectionner les correspondances dites inliers, c'est-à-dire compatibles avec un même modèle géométrique malgré du bruit ou des erreurs de détection.
3. *Conversion de la matrice fondamentale en matrice $R t$* : 
À partir de la matrice $F$, la fonction `get_Rt` applique une décomposition en valeurs singulières (SVD) afin d'en extraire la rotation $R$ et la translation $t$, constituant ensemble la matrice de pose $T=[R|t]$. 
#figure(
  ```python
  def get_Rt(F : np.ndarray) -> np.ndarray:
    # Essential matrix decomposition to extract rotation and translation
    W = np.mat([[0,-1,0],[1,0,0],[0,0,1]])
    U,d,Vt = np.linalg.svd(F)
    assert np.linalg.det(U) > 0
    if np.linalg.det(Vt) < 0:
        Vt *= -1
    R = np.dot(np.dot(U, W), Vt)
    if np.sum(R.diagonal()) < 0:
        R = np.dot(np.dot(U, W.T), Vt)
    t = U[:, 2]
    ret = np.eye(4)
    ret[:3, :3] = R
    ret[:3, 3] = t
    return ret
    ```,
  kind: "code",
  supplement: [code],
    caption: [Implémentation de la fonction permettant de récupérer la matrice $R t$ à partir d'une matrice fondamentale]
)

4. *Transformation dans le repère monde* : La pose estimée est exprimée dans le repère de la caméra. Elle est ensuite transformée dans le repère monde à l'aide de la matrice `TB_S` (calibration extrinsèque de la caméra), via une multiplication matricielle. Le résultat est stocké dans `frame_1.pose`.

5. *Filtrage final des points inliers* : Les indices des correspondances inliers sont renvoyés (idx1_inliers, idx2_inliers), ce qui permettra de ne trianguler que des points fiables dans l'étape suivante.

=== Implémentation de l'étape `triangulation`
Cette étape permet d'estimer des coordonnées 3D pour chaque couple de points `inliers`. L'implémentation dans est structurée en deux parties principales : 
1. *La triangulation du point* : calcul des coordonnées 3D en se basant sur la géométrie projective. 
2. *Le tracking du point* : gestion de la carte (ajout, mise à jour ou réutilisation d'un point 3D existant).

==== La triangulation du point
Cette première phase applique une triangulation linéaire entre les points correspondants des deux images. Elle repose sur le principe que l'intersection de deux rayons de vision (issus des poses caméra et des coordonnées 2D normalisées) donne un point dans l'espace 3D.

#figure(
  ```python
  def triangulate(idx1: np.ndarray, idx2: np.ndarray, frame_1: Frame, frame_2: Frame, mapp: Map) -> np.ndarray:

    # Extract matched points in normalized coordinates
    pts1 = frame_1.pts[idx1]
    pts2 = frame_2.pts[idx2]
    
    pts4d = np.zeros((len(idx1), 4))

    # Get inverse poses for triangulation
    pose1 = np.linalg.inv(frame_1.pose)
    pose2 = np.linalg.inv(frame_2.pose)

    # Triangulate each point pair using linear triangulation
    for i, (pt1, pt2) in enumerate(zip(add_ones(pts1), add_ones(pts2))):
        # Build linear system for triangulation
        A = np.zeros((4, 4))

        # Fill matrix with projection equations
        A[0] = pt1[0] * pose1[2] - pose1[0]
        A[1] = pt1[1] * pose1[2] - pose1[1]
        A[2] = pt2[0] * pose2[2] - pose2[0]
        A[3] = pt2[1] * pose2[2] - pose2[1]

        # Solve using SVD
        _, _, vt = np.linalg.svd(A)

        # Solution is last row of V^T (smallest singular value)
        pts4d[i] = vt[3]

    # Normalize homogeneous coordinates and filter valid points
    pts4d /= pts4d[:, 3:]
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)
    # [...]
    ```,
  kind: "code",
  supplement: [code],
    caption: [Implémentation de la partie `triangulation du point` dans la fonction de trinagulation]
)

Cette partie fonctionne comme ceci de la manière suivante: 
- `pose1` et `pose2` sont le pose inversées des caméras, permettant de passer du repère monde vers le repère caméra
- Pour chaque paire de points inliers `(pt1, pt2)`, un système linéaire est construit selon le modèle de projection $$$
x=P_X
$$$
- La solution est obtenue par SVD en prenant le vecteur propre associé à la plus petite valeur singulière.
- Les points sont ensuite normalisés en coordonnées homogènes 3D $(x,y,z,1)$ et un filtre est appliqué : on ne garde que les points avec une profondeur positive et suffisamment éloignés de la caméra.

==== Le tracking du point
Nous ne souhaitons pas garder tout les points, car certains peuvent avoir déjà été calculés précédemment et nous voulons pouvoir détecter ceci. Nous allons donc nous appuyer sur les descripteurs `ORB` pour savoir si un point est nouveau ou non. 

En premier, chaque point triangulé est comparé à ceux déjà enregistrés dans la carte (`mapp`) en utilisant la fonction `find_existing_point(...)`. Cette fonction applique une distance de Hamming entre descripteurs pour juger de la similarité.

Grâce à ceci, on pourra détecter 3 cas : 
- *Cas 1* : le point existe déjà (dans frame_1)
  → on met à jour sa position par moyenne pondérée, et on ajoute une nouvelle observation pour frame_2 s'il s'agit du même point (sinon on crée un point pour frame_2).
- *Cas 2* : le point existe déjà (dans frame_2)
  → idem, mais inversé : mise à jour avec l'observation de frame_1.
- *Cas 3* : point totalement nouveau
  → on crée un nouveau point, associé aux deux keypoints (dans les deux images), et on l'ajoute à la carte.

=== Implémentation de l'étape `bundle adjustment`
Le Bundle Adjustment (BA) est une étape d'optimisation globale de la carte SLAM. Son but est de réduire l'erreur de reprojection en ajustant conjointement : 
- Les poses de caméra 
- Les coordonnées 3D des points dans l'environnement

Cette étape appartient au backend du pipeline SLAM et est cruciale pour garantir la cohérence géométrique à long terme, en particulier lorsque plusieurs frames ont été intégrées. Dans notre projet, elle est exécutée régulièrement, par exemple toutes les 25 images, ainsi qu'une dernière fois à la fin de la reconstruction

L'implémentation repose sur la librairie "g2o", spécialisée dans la résolution de problèmes de type graphes factorisés. L'optimisation est formulée comme un graphe, où :
- les nœuds (vertices) représentent les variables à optimiser :
  - les poses des caméras (une par frame),
  - les positions des points 3D (uniquement ceux observés dans ≥ 2 images).
- les arêtes (edges) relient chaque point 3D à la caméra depuis laquelle il a été observé, via sa projection 2D (dans l'image).

En somme, l'algorithme cherche à minimiser la somme des erreurs de reprojection sur toutes les observations.

==== Déroulement de l'algorithme
- *Initialisation du graphe* : Un graphe d'optimisation est créé, dans lequel chaque pose de caméra est représentée comme un nœud. La première pose est fixée pour servir de repère global. Les paramètres intrinsèques de la caméra sont ajoutés une seule fois et utilisés dans toutes les projections.

- *Ajout des points 3D* : Les points triangulés observés dans au moins deux images sont ajoutés comme nœuds 3D.

- *Création des observations* : Chaque observation d'un point dans une image crée une arête entre la pose de la caméra et le point 3D. L'arête encode la position observée dans l'image. Ces connexions constituent les contraintes à minimiser dans l'optimisation.

- *Optimisation du graphe* : L'algorithme ajuste toutes les poses et les points 3D pour réduire l'erreur globale de reprojection. Il en résulte une scène reconstruite plus cohérente et précise.

- *Mise à jour des données* : Les poses des caméras sont mises à jour dans les objets Frame. Les coordonnées 3D optimisées remplacent celles issues de la triangulation. 

Cette optimisation globale constitue une étape clé pour assurer la cohérence spatiale de l'ensemble de la carte, en corrigeant les erreurs accumulées lors des estimations locales. Elle prépare ainsi le système à une meilleure robustesse lors des phases de détection d'objets et d'annotation 3D
