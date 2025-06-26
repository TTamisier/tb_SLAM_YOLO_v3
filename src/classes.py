from dataclasses import dataclass, field
from typing import Tuple, List
import numpy as np
from collections import Counter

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


class Point(object):
    def __init__(self, coord4D, mapp):
        self.observations = [] # List of (Frame, keypoint_idx)
        self.coord4D = coord4D
        self.id = len(mapp.points)
        self.labels = []

        # Initialisation des coordonnées 3D
        self.point3D_raw = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]
        self.point3D_optimized = coord4D[:3] / coord4D[3] if coord4D[3] != 0 else coord4D[:3]

        mapp.points.append(self)

    def add_observation(self, frame_1, keypoint_idx):
        self.observations.append((frame_1, keypoint_idx))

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