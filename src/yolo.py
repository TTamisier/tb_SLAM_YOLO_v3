from ultralytics import YOLO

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

        for box, cls_id in zip(xyxy, classes):
            x1, y1, x2, y2 = box
            class_label = model.names[int(cls_id)]
            detections.append({'bbox': (x1, y1, x2, y2), 'class_label': class_label})

    return detections

