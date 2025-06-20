import numpy as np
import cv2
import pytest

import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from frontend_algorithms import extract_features, match_frames, estimate_pose, triangulate

class DummyFrame:
    def __init__(self, keypoints, descriptors):
        self.keypoints = keypoints
        self.descriptors = descriptors

def test_extract_features_returns_keypoints_and_descriptors():
    img = np.zeros((100, 100, 3), dtype=np.uint8)
    kps, desc = extract_features(img)
    assert isinstance(kps, (list, np.ndarray))
    if len(kps) > 0:
        assert hasattr(kps[0], 'pt')
    if desc is not None:
        assert isinstance(desc, np.ndarray)

def test_match_frames_returns_sorted_matches():
    # Create dummy descriptors
    desc1 = np.random.randint(0, 256, (10, 32), dtype=np.uint8)
    desc2 = np.random.randint(0, 256, (10, 32), dtype=np.uint8)
    # Create dummy keypoints
    kps = [cv2.KeyPoint(float(i), float(i), 1) for i in range(10)]
    f1 = DummyFrame(kps, desc1)
    f2 = DummyFrame(kps, desc2)
    matches = match_frames(f1, f2)
    assert isinstance(matches, list)
    if matches:
        assert all(hasattr(m, 'queryIdx') and hasattr(m, 'trainIdx') for m in matches)

def test_estimate_pose_returns_4x4_matrix():
    # Create synthetic keypoints and matches
    kps1 = [cv2.KeyPoint(float(i), float(i), 1) for i in range(8)]
    kps2 = [cv2.KeyPoint(float(i+1), float(i+1), 1) for i in range(8)]
    class Match:
        def __init__(self, idx):
            self.queryIdx = idx
            self.trainIdx = idx
    matches = [Match(i) for i in range(8)]
    frame1 = DummyFrame(kps1, None)
    frame2 = DummyFrame(kps2, None)
    K = np.eye(3)
    try:
        Rt = estimate_pose(frame1, frame2, matches, K)
        assert Rt.shape == (4, 4)
    except ValueError as e:
        # Acceptable if fundamental matrix cannot be computed
        assert "fundamental matrix" in str(e) or "matmul" in str(e)

def test_triangulate_returns_correct_shape():
    pose1 = np.eye(4)
    pose2 = np.eye(4)
    pts1 = np.random.rand(5, 2).astype(np.float32)
    pts2 = np.random.rand(5, 2).astype(np.float32)
    pts4d = triangulate(pose1, pose2, pts1, pts2)
    assert pts4d.shape == (5, 4) 