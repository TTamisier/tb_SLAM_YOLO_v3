import numpy as np

class Map(object):
    def __init__(self):
        self.frames = []
        self.points = []
        #self.viewer = ViewerOpenGL()

    def display(self):
        poses = [f.pose for f in self.frames]
        pts = [p.pt[:3] * 0.01 for p in self.points]

        poses_array = np.array(poses) if poses else np.array([]).reshape(0, 4, 4)
        pts_array = np.array(pts) if pts else np.array([]).reshape(0, 3)

        #self.viewer.update(poses_array, pts_array)

    # def stop_viewer(self):
    #     self.viewer.stop()

class Point(object):
    def __init__(self, mapp, loc):
        # all the frames where the point appeared
        self.frames = []
        # the 3d location of the point (+ homogène)
        self.pt = loc
        
        self.idxs = []

        self.cls = []

        # assigns a unique ID to the point based on the current number of points in the map.
        self.id = len(mapp.points)
        # adds the point instance to the map's list of points.
        mapp.points.append(self)

    def add_observation(self, frame, idx):
        self.frames.append(frame)
        self.idxs.append(idx)

    def add_detected_class(self, labels):
        self.cls.append(labels)

    @property
    def observations(self):
        """
        Combine frames and idxs into a list of observations.
        Each observation is a tuple (frame, idx).
        """
        return list(zip(self.frames, self.idxs))