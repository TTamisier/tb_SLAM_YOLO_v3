== Modélisation des données

La modélisation des données vise à fournir une vue d'ensemble des informations manipulées dans le système, ainsi que des relations qu'elles entretiennent. Elle permet de mieux comprendre le flux d'informations entre les différents modules (SLAM, YOLO).

Dans le cas de ce projet, il y a plusieurs données qui nous intéresse :
1. *Les images (frames)* : Ce sont les images extraites du flux vidéo monoculaire. Elles sont le point d'entrée des modules SLAM et YOLO, et servent de support aux détections de features et d'objets. 
2. *Les points 2D (keypoints)* : Ils sont détectés dans chaque image par l'algorithme de SLAM (ex. ORB d'OpenCV). Ces points d'intérêt sont utilisés pour le feature matching entre les images, la triangulation et le calcul de la pose de la caméra. Ils peuvent aussi être associés aux détections d'objets si leur position se trouve à l'intérieur d'une boîte englobante YOLO.
3. *Les points 3D* : Ces derniers sont séparé en deux type de données différentes : 
  1. *Point 3D stéréo* : Résultant de la triangulation des points 2D appairé entre plusieurs vues, ces points décrivent la géométrie de l'environnement en coordonnées spatiales (x, y, z). 
  2. *Point 3D post-BA* : Ceux-ci représente les points 3D après optimisation. C'est eux qui constituent la version finale de la carte reconstruite par SLAM.  
4. *Les bounding boxes* : Générées par YOLO, elles comprennent les coordonnées des boîtes, les classes d'objets détectés et un score de confiance. Ces données sont associées à l'image courante et peuvent être croisées avec les keypoints pour propager des labels aux points 3D correspondants.

#figure(
  image("../../img/diagrams/system_pipeline-Data EA.png"),
  caption: "Diagramme EA des données présentes dans le système"
)

Il est crucial, lors de la conception des structures de données, de permettre une navigation fluide entre les entités : remonter d'un point 3D à son origine 2D, à l'image source ou à la détection associée. Cela garantit la cohérence entre les différents niveaux d'abstraction.

=== Exploitation des données dans le système

/*
- afin de pouvoir assurer une bonne navigation dans les données, il faut avoir définir des classes cohérentes qui vont gérer les données mentionnées ci-dessus.
- idée 1
  - Map : C'est ce qui représente notre "terrain de jeu", dedans on veut pouvoir retrouver les frames utilisées et les points présents
  - Points : C'est les points qui sont dans l'environnement. Il doit être identifiable, avoir des coordonnées 3D et être lié des observations 2D (xy + frame) ET les classes YOLO associées
  - Frame : Ce sont les frames de la camera, on veut connaitre les keypoints détectés, la pose et les bounding boxes 
*/ 

#figure(
  image("../../img/diagrams/class_diagram_3.png", width: 80%),
  caption: [Diagramme des classes fondamentales de l'application]
)

==== La classe `Map`
La classe `Map` représente notre environemment de travail, aussi bien 2D que 3D. Il contient une liste de référence vers le Frame qui le compose et également une liste des Points présents. Ces deux informations représente l'entièreté des données exploitée dans ce système.

La classe `Map`de base ressemble à ceci : 
#figure(
  ```python
  class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []
        self.point_tracking_history = {}  # point_id -> list of (frame_id, keypoint_idx)
  ```,
  kind: "code",
  supplement: [code],
  caption: [Implémentation de base de la classe `Map`])
)

==== La classe `Frame`
La classe `Frame` représente une image ainsi que les métadonnées qui la caractérise. Les éléments les plus importants sont : 
- *K* : Matrice créée à partir des paramètres intrinsèques de la caméra
- *keypoints* : les features extraites par l'algorithme ORB lors de l'opération `feature_extraction`
- *pts* : Ce sont les coordonnées 2D des keypoints
- *descriptors* : Ce sont les matrices qui décrivent les point clés trouvés sur l'image
- *pose* : il s'agit de la position et rotation de la caméra dans l'environnement 

#figure(
  ```python
  class Frame(object):
      def __init__(self, img, mapp, K):
          self.K = K
          self.Kinv = np.linalg.inv(self.K)

          self.origin_img = img # Path to image

          self.keypoints = [] # List of keypoints
          self.pts = []
          self.descriptors = [] # List of descriptors of keypoints
          
          self.bboxes = []
          self.pose = np.eye(4) # Camera pose of frame
          self.id = len(mapp.frames) # Unique ID for frame
          self.point_indices = {}  # keypoint_idx -> Point
          mapp.frames.append(self)
  ```,
  kind: "code",
  supplement: [code],
  caption: [Implémentation de la classe `Frame`])

==== La classe `Point`
Un `Point` est une classe qui représente un point détecté dans une frame. Cette classe nous permet de tracker l'apparition du points à travers différentes frames et surtout nous pouvons stocker ces coordonnées 2D dans chaque Frame tout en enregistrant ses coordonnées 4D (3D + homogène).

La classe `Point` de base ressemble à ceci :
#figure(
  ```python
class Point(object):
    def __init__(self, coord4D, mapp):
        self.id = len(mapp.points)
        self.observations = [] # List of (Frame, keypoint_idx)
        self.coord4D = coord4D
        self.labels = []
        self.track_length = 1  # Nombre de frames où ce point a été observé

        # Initialisation des coordonnées 3D
        self.point3D_raw = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]
        self.point3D_optimized = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]

        mapp.points.append(self)
  ```,
  kind: "code",
  supplement: [code],
  caption: [Implémentation de base de la classe `Point`])
)

On peut voir ci-dessus, que chaque point à une liste de `labels`. Ce sont les classes détectées par l'alforithme YOLO sur l'image en question. Tous les points ont entre 0 et $n$ labels. On peut également remarquer que nous concervons deux types de points 3D : 
- *point3D_raw* : Ce sont les points 3D "brute", c'est-à-dire qu'il n'y a pas encore eu d'optimisation dessus
- *point3D_optimized* : Ce sont les points 3D après avoir été optimisés, notamment par le "bundle adjustement"

A la fin de l'initialisation, le point se rajoute lui même à la liste de points de la map. 

=== Changement de repères dans le système 

Dans ce système, plusieurs changements de repères sont nécessaires pour la reconstruction SLAM, mais également fusionner les données SLAM et YOLO. Chaque module travaille dans un espace propre qu'il faut systématiquement ramener à un référentiel commun pour construire une carte 3D cohérente. 
#figure(
  image("../../img/diagrams/system_pipeline-Data transformation.png"),
  caption: [Chaine de transformation d'un point 2D à un point 3D dans le SLAM]
)
==== Les différents repères
/*
Repère monde : Position « réelle » des objets.
Repère caméra : Centré sur la caméra, son axe Z pointe vers l'avant.
Repère image : Un plan perpendiculaire à Zc, à distance focale f.
Repère pixel : En pixels, souvent l'origine est en haut à gauche
*/
- *Repère monde* ($R_w$) : le référentiel global du système. C'est dans ce repère que sont exprimés les poses des caméras et les points 3D finaux. Noté $P_w = mat(X_m; Y_m; Z_m)$.
- *Repère caméra* ($R_c$) : centré sur la caméra, avec $Z_c$ pointant vers l'avant. Obtenu via la pose caméra : $P_c = R \cdot P_w + t$.
- *Repère image* ($R_i$) : projection perspective sur le plan image (focale). Coordonnées homogènes : $p_i = K \cdot P_c$.
- *Repère pixel* ($R_p$) : système discret de l'image, exprimé en pixels. On normalise les coordonnées homogènes pour obtenir $[u, v]$.

=== Paramètres intrinsèques et extrinsèques

- Matrice **intrinsèque** $K$ : contient la focale $(f_x, f_y)$ et le centre optique $(c_x, c_y)$.
$$$
  K = mat(
  f_x, 0, c_x;
  0, f_y, c_y;
  0, 0, 1
  )
$$$
- Matrice *extrinsèque* $[R|t]$ : encode la pose de la caméra par rapport au repère monde (issue du SLAM).

=== Remarques
Une bonne gestion des repères est indispensable : une erreur dans la calibration ou dans les conversions peut provoquer des erreurs qui vont s'accumuler au fur est à mesure de la progression du SLAM et fausser entièrement la carte générée.

