"""
 ******************************************************************************
 * @file        : classes.py
 * @brief       : implementation of the classes used in the project.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : The basis of these classes are from the original code, adapted and improved to
 *                better fit the projects needs.
"""
from dataclasses import dataclass, field
from typing import Tuple, List
import numpy as np
from collections import Counter
import cv2
import os
import sys

sys.path.append(os.path.abspath("../src"))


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

# Class from the original code, adapted and improved to better fit the projects needs.
class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []
        # Track point observations across frames
        self.point_tracking_history = {}  # point_id -> list of (frame_id, keypoint_idx)

    def find_existing_point(self, descriptor, frame, keypoint_idx, threshold=0.3):
        """
        Cherche si un point 3D existant correspond à cette feature
        en utilisant la similarité des descripteurs
        """
        if len(self.points) == 0:
            return None

        best_match = None
        best_distance = float('inf')
        # Calculate maximum allowed Hamming distance based on threshold
        max_hamming_distance = threshold * len(descriptor) * 8

        for point in self.points:
            # Only consider points observed in recent frames (more strict matching)
            recent_observations = [obs for obs in point.observations if frame.id - obs[0].id < 2]
            if not recent_observations:
                continue

            # Get the most recent observation of this point
            latest_frame, latest_kp_idx = recent_observations[-1]
            if latest_kp_idx < len(latest_frame.descriptors):
                existing_descriptor = latest_frame.descriptors[latest_kp_idx]
                # Calculate Hamming distance between descriptors
                distance = cv2.norm(descriptor, existing_descriptor, cv2.NORM_HAMMING)
                if distance < best_distance and distance < max_hamming_distance:
                    best_distance = distance
                    best_match = point

        # Additional criterion: distance must be very small to be considered a match
        if best_match is not None and best_distance > max_hamming_distance * 0.5:
            return None

        return best_match

    def update_point_position(self, point, new_coord4D, frame, keypoint_idx):
        """
        Met à jour la position d'un point existant avec une nouvelle observation
        """
        # Weighted average of coordinates (more weight to recent observations)
        alpha = 0.7  # Weight for new observation
        point.coord4D = alpha * new_coord4D + (1 - alpha) * point.coord4D
        point.update_coordinates(point.coord4D)
        
        # Add new observation to the point
        point.add_observation(frame, keypoint_idx)
        frame.point_indices[keypoint_idx] = point

# Class from the original code, adapted and improved to better fit the projects needs.
class Point(object):
    def __init__(self, coord4D, mapp):
        # List of (Frame, keypoint_idx) observations
        self.observations = []
        self.coord4D = coord4D
        self.id = len(mapp.points)
        # Object labels associated with this point
        self.labels = []
        # Number of frames where this point has been observed
        self.track_length = 1

        # Initialize 3D coordinates (convert from homogeneous to 3D)
        self.point3D_raw = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]
        self.point3D_optimized = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]

        mapp.points.append(self)

    def add_observation(self, frame_1, keypoint_idx):
        # Add new observation and update track length
        self.observations.append((frame_1, keypoint_idx))
        self.track_length = len(self.observations)

    def update_coordinates(self, new_coord4D):
        # Update coordinates after backend optimization
        self.coord4D = new_coord4D
        self.point3D_optimized = new_coord4D[:3] / new_coord4D[3] if new_coord4D[3] != 0 else new_coord4D[:3]

    def get_coord3D_raw(self):
        # Return raw 3D coordinates (before backend optimization)
        return self.point3D_raw

    def get_coord3D_optimized(self):
        # Return optimized 3D coordinates (after backend optimization)
        return self.point3D_optimized

    def get_majority_label(self):
        # Return most common label using majority voting
        if not self.labels:
            return None
        return Counter(self.labels).most_common(1)[0][0]

    @property
    def final_label(self):
        # Property to get the majority label
        return self.get_majority_label()

    def is_recently_observed(self, current_frame_id, max_frames_ago=3):
        # Check if point was observed recently (within max_frames_ago frames)
        if not self.observations:
            return False
        latest_frame_id = max(obs[0].id for obs in self.observations)
        return current_frame_id - latest_frame_id <= max_frames_ago

# Class from the original code, adapted and improved to better fit the projects needs.
class Frame(object):
    def __init__(self, img, mapp, K):
        # Camera intrinsic matrix and its inverse
        self.K = K
        self.Kinv = np.linalg.inv(self.K)

        # Original image path
        self.origin_img = img

        # Keypoint detection results
        self.keypoints = []
        self.pts = []
        self.descriptors = []
        
        # Detected objects in this frame
        self.bboxes: List[DetectedObject] = []
        # Camera pose (4x4 transformation matrix)
        self.pose = np.eye(4)
        # Unique frame ID
        self.id = len(mapp.frames)
        # Mapping from keypoint index to 3D point
        self.point_indices = {}
        mapp.frames.append(self)

    def add_keypoint(self, keypoint, descriptor, point=None):
        # Add keypoint with optional 3D point association
        idx = len(self.keypoints)
        self.keypoints.append(keypoint)
        self.descriptors.append(descriptor)
        if point is not None:
            self.point_indices[idx] = point

    def get_points_in_frame(self):
        # Return all 3D points visible in this frame
        return list(self.point_indices.values())

    def get_tracked_points(self):
        # Return points that have been tracked across multiple frames
        return [point for point in self.point_indices.values() if point.track_length > 1]