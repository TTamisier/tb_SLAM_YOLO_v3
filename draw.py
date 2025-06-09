import numpy as np
from OpenGL.GL import *

def draw_points(points):
    """
    Draws 3D points.
    Args:
        points (np.ndarray): shape (N, 3), list of 3D points.
    """
    glBegin(GL_POINTS)
    for p in points:
        glVertex3f(p[0], p[1], p[2])
    glEnd()

def draw_camera(poses, w=1.0, h_ratio=0.75, z_ratio=0.6):
    """
    Draws camera frustums.
    Args:
        poses (np.ndarray): shape (N, 4, 4), list of 4x4 camera poses.
        w (float): width of the frustum.
        h_ratio (float): height ratio.
        z_ratio (float): depth ratio.
    """
    h = w * h_ratio
    z = w * z_ratio

    for pose in poses:
        glPushMatrix()

        # OpenGL expects column-major flattened array
        glMultTransposeMatrixd(pose.T.flatten())

        glBegin(GL_LINES)
        # Draw pyramid edges from origin to frustum corners
        for vx, vy in [
            (w, h), (w, -h), (-w, -h), (-w, h)
        ]:
            glVertex3f(0, 0, 0)
            glVertex3f(vx, vy, z)

        # Draw frustum base edges
        glVertex3f(w, h, z); glVertex3f(w, -h, z)
        glVertex3f(-w, h, z); glVertex3f(-w, -h, z)
        glVertex3f(-w, h, z); glVertex3f(w, h, z)
        glVertex3f(-w, -h, z); glVertex3f(w, -h, z)

        glEnd()

        glPopMatrix()