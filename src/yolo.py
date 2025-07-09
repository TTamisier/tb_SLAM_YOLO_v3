"""
 ******************************************************************************
 * @file        : yolo.py
 * @brief       : Implementation of the YOLO object detection for the project.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This file has been written by the student.
"""
from ultralytics import YOLO
from classes import DetectedObject
from log_manager import logger

# Load pre-trained YOLO model for object detection
model = YOLO('src/yolo_models/yolo11n.pt') 

def detect_objects(image, frame):
    logger.info("YOLO : Detecting objects in frame")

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

def point_in_bbox(point, bbox):
    # Check if point (x, y) is inside bounding box (x1, y1, x2, y2)
    x, y = point
    x1, y1, x2, y2 = bbox.bbox
    return x1 <= x <= x2 and y1 <= y <= y2