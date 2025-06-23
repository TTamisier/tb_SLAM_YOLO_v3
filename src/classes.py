import numpy as np


class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []


class Point(object):
    def __init__(self, coord4D, mapp):
        self.observations = [] # List of (Frame, keypoint_idx)
        self.coord4D = coord4D
        self.id = len(mapp.points)
        mapp.points.append(self)

    def add_observation(self, frame_1, keypoint_idx):
        self.observations.append((frame_1, keypoint_idx))


class Frame(object):
    def __init__(self, img, mapp, K):
        self.K = K
        self.Kinv = np.linalg.inv(self.K)

        self.origin_img = img # Path to image

        self.keypoints = None # List of keypoints
        self.pts = []
        self.descriptors = None # List of descriptors of keypoints
        
        self.bboxes = []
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