== Analyse du couplage de SLAM et YOLO
L'objectif du couplage entre SLAM et YOLO est de produire une représentation 3D de l'environnement qui soit enrichie par des annotations sémantiques d'objets détectés. Chaque technologie opère sur les images issues du même flux vidéo, mais selon des modalités différentes.

=== Complémentarité des modules
- *SLAM monoculaire* extrait des keypoints (points clés ou points caractéristiques) à partir d'une image et il les fait correspondre avec les images suivantes pour estimer la pose de la caméra. Il va ensuite créer des points 3D de ces keypoints générant ainsi un nuage de points et une estimation de la trajectoire de la caméra.
- *YOLO* effectue une détection d'objets sur une image. Pour chaque image, il définit des boîtes englobantes (bounding box) associées à une classe (« chaise », « porte », « écran », etc.) avec un score de confiance

=== Méthode d'association
L'association entre les deux modules repose sur la superposition des résulats 2D :
- Pour chaque frame, les keypoints extraits par SLAM sont testés pour voir s'ils se situent à l'intérieur d'une des boîtes générées par YOLO.
- Si un keypoint est inclus dans une bounding box, le label de cette boîte est associé au point.
- Lors de la reconstruction 3D par triangulation, ces labels sont associés aux points 3D correspondants.

Le résultat est une carte 3D annotée : certains points 3D contiennent une information sémantique issue de la détection d'objets.

=== Défis du couplage
Ce couplage soulève plusieurs défis techniques :
- Imprécision des détections : Les bounding boxes peuvent être trop larges ou floues, introduisant une ambiguïté dans l'association.
- Mouvements d'objets : Les objets en mouvement sont mal gérés par les modules SLAM classiques, ce qui peut fausser la reconstruction ou l'association.
- Triangulation limitée : Certains keypoints ne peuvent pas être triangulés s'ils ne sont visibles qu'à une seule image ou mal détectés.