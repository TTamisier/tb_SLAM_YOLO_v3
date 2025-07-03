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
    bbox: Tuple[float, float, float, float]  # (x1, y1, x2, y2)
    class_id: str
    confidence: float = 1.0
    frame_id: int = -1
    associated_point_ids: List[int] = field(default_factory=list)

    def __post_init__(self):
        if self.associated_point_ids is None:
            self.associated_point_ids = []

class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []
        self.point_tracking_history = {}  # point_id -> list of (frame_id, keypoint_idx)

    def find_existing_point(self, descriptor, frame, keypoint_idx, threshold=0.7):
        """
        Cherche si un point 3D existant correspond à cette feature
        en utilisant la similarité des descripteurs
        """
        if len(self.points) == 0:
            return None
            
        # Comparer avec tous les points existants
        best_match = None
        best_distance = float('inf')
        
        for point in self.points:
            # Vérifier si le point a des observations récentes (dans les 5 dernières frames)
            recent_observations = [obs for obs in point.observations 
                                 if frame.id - obs[0].id < 5]
            
            if not recent_observations:
                continue
                
            # Prendre le descripteur le plus récent de ce point
            latest_frame, latest_kp_idx = recent_observations[-1]
            if latest_kp_idx < len(latest_frame.descriptors):
                existing_descriptor = latest_frame.descriptors[latest_kp_idx]
                
                # Calculer la distance Hamming entre les descripteurs
                distance = cv2.norm(descriptor, existing_descriptor, cv2.NORM_HAMMING)
                
                if distance < best_distance and distance < threshold * len(descriptor) * 8:
                    best_distance = distance
                    best_match = point
        
        return best_match

    def update_point_position(self, point, new_coord4D, frame, keypoint_idx):
        """
        Met à jour la position d'un point existant avec une nouvelle observation
        """
        # Moyenne pondérée des coordonnées (plus de poids aux observations récentes)
        alpha = 0.7  # Poids pour la nouvelle observation
        point.coord4D = alpha * new_coord4D + (1 - alpha) * point.coord4D
        point.update_coordinates(point.coord4D)
        
        # Ajouter la nouvelle observation
        point.add_observation(frame, keypoint_idx)
        frame.point_indices[keypoint_idx] = point


class Point(object):
    def __init__(self, coord4D, mapp):
        self.observations = [] # List of (Frame, keypoint_idx)
        self.coord4D = coord4D
        self.id = len(mapp.points)
        self.labels = []
        self.track_length = 1  # Nombre de frames où ce point a été observé

        # Initialisation des coordonnées 3D
        self.point3D_raw = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]
        self.point3D_optimized = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]

        mapp.points.append(self)

    def add_observation(self, frame_1, keypoint_idx):
        self.observations.append((frame_1, keypoint_idx))
        self.track_length = len(self.observations)

    def update_coordinates(self, new_coord4D):
        """Met à jour les coordonnées après optimisation backend"""
        self.coord4D = new_coord4D
        self.point3D_optimized = new_coord4D[:3] / new_coord4D[3] if new_coord4D[3] != 0 else new_coord4D[:3]

    def get_coord3D_raw(self):
        """Retourne les coordonnées 3D brutes (avant backend)"""
        return self.point3D_raw

    def get_coord3D_optimized(self):
        """Retourne les coordonnées 3D optimisées (après backend)"""
        return self.point3D_optimized

    def get_majority_label(self):
        if not self.labels:
            return None
        # Majority vote
        return Counter(self.labels).most_common(1)[0][0]

    @property
    def final_label(self):
        return self.get_majority_label()

    def is_recently_observed(self, current_frame_id, max_frames_ago=3):
        """Vérifie si le point a été observé récemment"""
        if not self.observations:
            return False
        latest_frame_id = max(obs[0].id for obs in self.observations)
        return current_frame_id - latest_frame_id <= max_frames_ago


class Frame(object):
    def __init__(self, img, mapp, K):
        self.K = K
        self.Kinv = np.linalg.inv(self.K)

        self.origin_img = img # Path to image

        self.keypoints = [] # List of keypoints
        self.pts = []
        self.descriptors = [] # List of descriptors of keypoints
        
        self.bboxes: List[DetectedObject] = []
        self.pose = np.eye(4) # Camera pose of frame
        self.id = len(mapp.frames) # Unique ID for frame
        self.point_indices = {}  # keypoint_idx -> Point
        mapp.frames.append(self)

    def add_keypoint(self, keypoint, descriptor, point=None):
        idx = len(self.keypoints)
        self.keypoints.append(keypoint)
        self.descriptors.append(descriptor)
        if point is not None:
            self.point_indices[idx] = point

    def get_points_in_frame(self):
        """Retourne tous les points 3D visibles dans cette frame"""
        return list(self.point_indices.values())

    def get_tracked_points(self):
        """Retourne les points qui sont trackés depuis plusieurs frames"""
        return [point for point in self.point_indices.values() if point.track_length > 1]