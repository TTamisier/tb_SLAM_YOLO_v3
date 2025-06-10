from viewer_opengl import ViewerOpenGL
import numpy as np

class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []
        self.viewer = ViewerOpenGL()

    def display(self):
        poses = [f.pose for f in self.frames]
        pts = [p.pt[:3] * 0.01 for p in self.points]

        poses_array = np.array(poses) if poses else np.array([]).reshape(0, 4, 4)
        pts_array = np.array(pts) if pts else np.array([]).reshape(0, 3)

        self.viewer.update(poses_array, pts_array)

    def stop_viewer(self):
        self.viewer.stop()

class Point(object):
    def __init__(self, mapp, loc):
        self.frames = []
        self.pt = loc
        self.idxs = []

        self.id = len(mapp.points)
        mapp.points.append(self)

    def add_observation(self, frame, idx):
        self.frames.append(frame)
        self.idxs.append(idx)
