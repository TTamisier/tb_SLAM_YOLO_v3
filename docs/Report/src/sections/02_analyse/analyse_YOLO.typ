== Analyse YOLO
*YOLO* ou *You Only Look Once* est une famille d'algorithme de réseau de neuronal qui permet de détecter des objets et leur bounding box dans une image. C'est un algorithme « single shot » c.à.d. qu'il ne passe qu'une fois dans le réseau neuronal. Ce passage unique dans le réseau lui donne un vitesse plus grande qui lui permet de faire de la détection en temps réel.

=== Comment ça fonctionne ?
1. *Division de l'image* : L'image donnée en entrée est divisée en grille où chaque cellule est responsable de prédire un nombre fixe de _bounding boxes_ et le score de confiance qui leur est associé.
2. *Prédiction par cellule* : Chaque _bounding box_ comprend les coordonnées de la boîte, le score de confiance qui indique la probabilité que la boîte contienne un objet et la probabilité pour chaque classe d'objet. Un score final est ensuite calculé en fonction de la confiance et de la probabilité de classe.
3. *Filtrage des détections* : Dans cette étape, on élimine les prédictions qui ne dépasse pas le seuil de confiance et on élimine également les doublons.
4. *Output* : En sortie, on obtient une liste de bounding box avec leur classe et le score de confiance associé.

=== Les différentes version de YOLO
Dans le cadre de se projet, nous utilisons YOLO pour faire de la détection d'objet dans l'environnement SLAM. Cependant, il existe plusieurs implémentation de YOLO qui présente des caractéristiques différentes. Nous analysons ici quatre versions pertinentes : YOLOv5, YOLOv8, YOLOv11, et YOLOv12.

==== YOLOv5
Le modèle YOLOv5 est sorti en 2020 et est rapidement devenu un standard de l'industrie
grâce à son équilibre entre facilité d'utilisation, rapidité et précision. Son architecture est optimisée pour un entraînement et une inférence rapide.
 
*Avantages*
- Optimisé pour le traitement en temps réel
- API simple et bien documentée (Ultralytics Hub, PyTorch natif)
- Large communauté et nombreuses ressources en ligne
- Faible consommation de ressources (CPU ou GPU léger)

*Limitations*
- La vitesse d'inférence veut dire que la précision n'est pas autant élevée que d'autre modèle plus gourmands
- Créer pour la détection d'objets principalement, la possibilité de segmentation n'a été ajoutée que plus tard

*Conclusion*
Notre système peut bénéficier de la rapidité de ce modèle car nous avons un agent mobile qui doit analyser l'image en temps réel. Néanmoins, sa précision pourrait limiter sa performance dans des environnements denses ou partiellement obstrués.

==== YOLOv8
Le modèle YOLOv8 est sorti en 2023 et se démarque des autres modèles en supportant un panel complet de tâches vision AI comme la détection, la segmentation, la classification, l'estimation des poses et l'orientation des bounding boxes.

*Avantages*
- Amélioration de la précision et de la vitesse par rapport à YOLOv5
- Polyvalence grâce à la prise en charge native de la segmentation, classification, pose, etc.
 
*Limitation*
- Demande computationnelle plus élevée pour les modèles de grande taille (YOLOv8-L, YOLOv8-X)
 
*Conclusion*
YOLOv8 est une bonne option pour ce projet. Il offre une précision supérieure et une
intégration simple avec les outils modernes, tout en étant adaptable à des tâches plus complexes (ex. : segmentation ou pose dans une reconstruction 3D). La seule réserve concerne sa consommation de ressources.

==== YOLOv11
Le modèle YOLOv11 est sorti en septembre 2024, c'est est la nouvelle génération de modèles Ultralytics, succédant à YOLOv8. Elle reprend les points forts de ses prédécesseurs tout en introduisant des optimisations architecturales majeures permettant comme un meilleure efficacité sur CPU et une meilleure précision. Comme
YOLOv8, YOLOv11 est conçu comme un framework multi-tâches, couvrant nativement la détection, la segmentation, la classification, la pose et les bounding boxes orientées.

*Avantages*
- Meilleure score de précision que YOLOv5 et YOLOv8 à taille équivalente
- Inference plus rapide, notamment sur CPU ce qui est utile pour des systèmes embarqués ou mobiles
- Architecture efficace avec moins de paramètres et de FLOPs nécessaires pour des performances comparables
- Polyvalence grâce à la prise en charge native de la détection, segmentation, classification, etc.

*Limitations*
- Ce modèle est récent à donc moins de documentation interne et externe que ces prédécesseurs.
- Coût computationnel élevé sur les variantes larges (YOLOv11-L, YOLOv11-X)

*Conclusion*
YOLOv11 est une excellente option, surtout si des performances de haut niveau sont requises pour la détection d'objets complexes ou en conditions difficiles (lumière variable, objets obstrués, etc.). Son amélioration en vitesse sur CPU pourrait aussi le rendre viable pour des prototypes embarqués.

==== Comparaison
#figure(
  image("../../img/chart-1752007842359.png"),
  caption: [Comparaison de performance de différents modèles YOLO. Sur l'axe des abscisse on y voit le temps entre l'upload de l'image et la sortie des labels détectés. L'axe des ordonnées représente la précision du modèle]
)

Ce graphique nous permet de comparer deux éléments :
- le mAP (mean Average Precision) : Chiffre unique qui résume la courbe precisionrecall, reflétant la performance d'un modèle.
- la latence d'inférence : c'est le délai entre la présentation d'une entrée à un modèle et la génération d'une prédiction à partir de cette entrée. 

Les conclusions que l'on peut tirer sont les suivantes :
- le modèle 11 à la meilleure précision
- le modèle 11 à la latence la plus basse