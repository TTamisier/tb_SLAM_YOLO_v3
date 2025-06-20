import numpy as np
import pytest

import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from classes import Map, Point, Frame

def test_map_initialization():
    mapp = Map()
    assert mapp.frames == []
    assert mapp.points == []

def test_frame_addition_to_map():
    mapp = Map()
    frame = Frame('img.png', mapp)
    assert frame in mapp.frames
    assert frame.origin_img == 'img.png'
    assert frame.pose.shape == (4, 4)
    assert frame.id == 0

def test_point_addition_to_map():
    mapp = Map()
    pt = np.array([1.0, 2.0, 3.0, 1.0])
    point = Point(pt, mapp)
    assert point in mapp.points
    assert np.allclose(point.coord3D, pt)
    assert point.id == 0
    assert point.observations == []

def test_point_observation():
    mapp = Map()
    frame = Frame('img.png', mapp)
    pt = np.array([1.0, 2.0, 3.0, 1.0])
    point = Point(pt, mapp)
    point.add_observation(frame, 5)
    assert point.observations == [(frame, 5)]

def test_frame_add_keypoint_and_point_indices():
    mapp = Map()
    frame = Frame('img.png', mapp)
    keypoint = (10.0, 20.0)
    descriptor = np.ones(32)
    pt = np.array([1.0, 2.0, 3.0, 1.0])
    point = Point(pt, mapp)
    frame.add_keypoint(keypoint, descriptor, point)
    assert frame.keypoints[0] == keypoint
    assert np.allclose(frame.descriptors[0], descriptor)
    assert frame.point_indices[0] == point 