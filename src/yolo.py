from ultralytics import YOLO
from classes import DetectedObject

model = YOLO('yolo_models/yolo11n.pt') 

def detect_objects(frame):
    results = model(frame)

    detections = []
    for result in results:  
        boxes = result.boxes

        if boxes is None or len(boxes) == 0:
            continue

        xyxy = boxes.xyxy.cpu().numpy()   # (n, 4)
        classes = boxes.cls.cpu().numpy() # (n,)
        confs = boxes.conf.cpu().numpy() if hasattr(boxes, 'conf') else [1.0]*len(classes)

        for box, cls_id, conf in zip(xyxy, classes, confs):
            x1, y1, x2, y2 = box
            class_label = model.names[int(cls_id)]
            detections.append(DetectedObject(bbox=(x1, y1, x2, y2), class_id=class_label, confidence=conf))
    return detections

