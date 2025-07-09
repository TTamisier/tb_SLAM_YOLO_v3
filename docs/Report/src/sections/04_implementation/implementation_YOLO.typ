== Implémentation du module YOLO
Cette section décrit l'implémentation du deuxième module du système, à savoir la détection d'objets dans une image. Pour ce faire, nous utilisons YOLO. Pour chaque image, ce modèle renvoie une série de boîtes englobantes 2D (bounding box), accompagnées de leur classe (ex. « chaise », « personne », etc.) et d'un score de confiance. Ces informations sont essentielles pour ensuite associer les objets détectés aux points 3D reconstruits par le SLAM.

#figure(
  ```python
  def detect_objects(image, frame):
    # Run YOLO inference on the image
    results = model(image)

    detections = []
    for result in results:  
        # Extract bounding boxes from YOLO results
        boxes = result.boxes

        if boxes is None or len(boxes) == 0:
            continue

        # Convert tensor results to numpy arrays
        xyxy = boxes.xyxy.cpu().numpy()   # (n, 4)
        classes = boxes.cls.cpu().numpy() # (n,)
        confs = boxes.conf.cpu().numpy() if hasattr(boxes, 'conf') else [1.0]*len(classes)

        # Process each detected object
        for box, cls_id, conf in zip(xyxy, classes, confs):
            # Filter detections by confidence threshold
            if conf < 0.5:
                continue
            x1, y1, x2, y2 = box
            # Get class label from model's class names
            class_label = model.names[int(cls_id)]
            # Create DetectedObject instance
            detections.append(DetectedObject(bbox=(x1, y1, x2, y2), class_id=class_label, confidence=conf))

    # Store detections in frame
    frame.bboxes = detections
    
    return None
    ```,
  kind: "code",
  supplement: [code],
    caption: [Implémentation de la détection d'objets avec YOLOv11 dans une image]
)

L'image reçue est directement transmise au modèle YOLO chargé en mémoire, dans notre cas YOLOv11. Celui-ci retourne une liste de prédictions, contenant les coordonnées des boîtes détectées, les identifiants de classe, et les scores de confiance associés. Ces résultats sont ensuite convertis en objets Python exploitables par le reste du système.

Pour chaque boîte détectée, un seuil de confiance est appliqué (ici fixé à `0.5`) afin de filtrer les détections peu fiables. Seules les boîtes dépassant ce seuil sont conservées. Chaque détection est ensuite encapsulée dans une instance de la classe `DetectedObject` (@detectedObjects_class), qui enregistre la position 2D de la boîte, la classe détectée, et une liste vide d'ID de points 3D associés (une liste vide qui sera remplie lors de l'étape du couplage entre SLAM et YOLO).

Enfin, la liste des objets détectés est stockée dans l'attribut `bboxes` de la frame en cours. Elle pourra ensuite être utilisée pour enrichir la reconstruction 3D avec des labels sémantiques.

#figure(
  ```python
  @dataclass
  class DetectedObject:
      # Bounding box coordinates (x1, y1, x2, y2)
      bbox: Tuple[float, float, float, float]
      class_id: str
      confidence: float = 1.0
      frame_id: int = -1
      # List of 3D point IDs associated with this object
      associated_point_ids: List[int] = field(default_factory=list)

      def __post_init__(self):
          # Initialize empty list if associated_point_ids is None
          if self.associated_point_ids is None:
              self.associated_point_ids = []
    ```,
  kind: "code",
  supplement: [code],
    caption: [classe servant à stocker les détections d'objets pour chaque image]
) <detectedObjects_class>