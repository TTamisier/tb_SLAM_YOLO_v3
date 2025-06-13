from ultralytics import YOLO

model = YOLO('yolo11n.pt') 

def detect_objects(frame):
    results = model(frame)

    detections = []
    for result in results:  # results est une liste de Results
        for box in result.boxes:  # Chaque result.boxes contient les boxes détectées
            x1, y1, x2, y2 = box.xyxy[0].cpu().numpy()
            class_label = model.names[int(box.cls[0])]
            detections.append({'bbox': (x1, y1, x2, y2), 'class_label': class_label})

    return detections

def detection_process(frame):
    detections= detect_objects(frame)
    return detections
