from ultralytics import YOLO
from classes import DetectedObject
from log_manager import logger
from datetime import datetime


model = YOLO('src/yolo_models/yolo11n.pt') 

def detect_objects(image, frame):
    logger.info("YOLO : Detecting objects in frame")

    results = model(image)

    detections = []
    for result in results:  
        boxes = result.boxes

        if boxes is None or len(boxes) == 0:
            continue

        xyxy = boxes.xyxy.cpu().numpy()   # (n, 4)
        classes = boxes.cls.cpu().numpy() # (n,)
        confs = boxes.conf.cpu().numpy() if hasattr(boxes, 'conf') else [1.0]*len(classes)

        for box, cls_id, conf in zip(xyxy, classes, confs):
            if conf < 0.5:
                continue
            x1, y1, x2, y2 = box
            class_label = model.names[int(cls_id)]
            detections.append(DetectedObject(bbox=(x1, y1, x2, y2), class_id=class_label, confidence=conf))

    frame.bboxes = detections
    
    return None

def assign_objects_to_points(frame):
    if frame.keypoints is not None:
        for idx, kp in enumerate(frame.keypoints):
            # Keypoint coordinates
            if hasattr(kp, 'pt'):
                x, y = kp.pt
            else:
                x, y = kp[0], kp[1]
            for det in frame.bboxes:
                if point_in_bbox((x, y), det) and idx in frame.point_indices:
                    point = frame.point_indices[idx]
                    if det.class_id is not None:
                        point.labels.append(det.class_id)
                        # Associer l'ID du point à l'objet détecté
                        if point.id not in det.associated_point_ids:
                            det.associated_point_ids.append(point.id)

def point_in_bbox(point, bbox):
    x, y = point
    x1, y1, x2, y2 = bbox.bbox
    return x1 <= x <= x2 and y1 <= y <= y2