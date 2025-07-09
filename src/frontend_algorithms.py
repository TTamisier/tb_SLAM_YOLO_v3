"""
 ******************************************************************************
 * @file        : frontend_algorithms.py
 * @brief       : Implementation of the frontend algorithms for SLAM.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This file is based on the code from LearnOpenCV's 
 *                "Monocular SLAM for Robotics implementation in python" project.
 *                It has been reworked to fit my project.
 *                The code that is unchanged from the original project will be annotated
 *                with comments indicating its origin.
"""

import cv2
import numpy as np
from skimage.measure import ransac
from skimage.transform import FundamentalMatrixTransform
import os
import sys

sys.path.append(os.path.abspath("../src"))


from classes import Frame, Map, Point
from log_manager import logger


def extract_features(img : np.ndarray, frame : Frame):
    '''
    Extract features from a given image with the ORB algorithm. 

    Args:
        - img: Input image in BGR format (as a numpy array).

    Returns:
        - kps: List of keypoints detected in the image.
        - desc: List of descriptors corresponding to the keypoints.
        - pts: Array of points in the image where keypoints were detected.
    '''
    logger.info("SLAM : Extracting features")

    # Initialize ORB feature detector
    orb = cv2.ORB_create()

    # Convert to grayscale for feature detection
    gray_img = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    # Detection
    pts = cv2.goodFeaturesToTrack(gray_img, 8000, qualityLevel=0.01, minDistance=10)

    if pts is None:
        return np.array([]), None

    # Convert corners to keypoints and compute ORB descriptors
    kps = [cv2.KeyPoint(f[0][0], f[0][1], 20) for f in pts]
    kps, desc = orb.compute(gray_img, kps)
    pts = np.array([(kp.pt[0], kp.pt[1]) for kp in kps])

    # Store features in frame and convert to normalized coordinates
    frame.keypoints = list(kps) if kps is not None else []
    frame.descriptors = desc
    frame.pts = np.dot(frame.Kinv, add_ones(pts).T).T[:, 0:2]

    return None

# Function from the original code.
def match_frames(f1 : Frame, f2: Frame) -> tuple:
    '''
    Match features between two frames using a brute-force matcher.
    
    Args:
        - f1: First frame containing keypoints and descriptors.
        - f2: Second frame containing keypoints and descriptors.
        
    Returns:
        - ret: Array of matched points between the two frames.
        - idx1: Indices of matched keypoints in the first frame.
        - idx2: Indices of matched keypoints in the second frame.
    '''
    logger.info("SLAM : Matching features")

    # Initialize brute-force matcher with Hamming distance
    bf = cv2.BFMatcher(cv2.NORM_HAMMING)
    matches = bf.knnMatch(f1.descriptors, f2.descriptors, k=2)

    ret = []
    idx1, idx2 = [], []
    for m, n in matches:
        # Apply Lowe's ratio test to filter good matches
        if m.distance < 0.75*n.distance:
            p1 = np.array(f1.pts[m.queryIdx])
            p2 = np.array(f2.pts[m.trainIdx])

            # Additional geometric constraint check
            if np.linalg.norm((p1-p2)) < 0.1:
                # Keep indices for triangulation
                idx1.append(m.queryIdx)
                idx2.append(m.trainIdx)
                ret.append((p1, p2))
                pass

    # Require minimum number of matches for pose estimation
    if len(ret) < 8:
        return None, None, None

    ret = np.array(ret)
    idx1 = np.array(idx1)
    idx2 = np.array(idx2)


    return ret, idx1, idx2

# Function from the original code.
def get_Rt(F : np.ndarray) -> np.ndarray:
    '''
    Compute the rotation and translation from the fundamental matrix F.

    Args:
        - F: Fundamental matrix (3x3 numpy array).

    Returns:
        - ret: 4x4 numpy array representing the pose (rotation and translation).
    '''
    # Essential matrix decomposition to extract rotation and translation
    W = np.mat([[0,-1,0],[1,0,0],[0,0,1]])
    U,d,Vt = np.linalg.svd(F)
    assert np.linalg.det(U) > 0
    if np.linalg.det(Vt) < 0:
        Vt *= -1
    R = np.dot(np.dot(U, W), Vt)
    if np.sum(R.diagonal()) < 0:
        R = np.dot(np.dot(U, W.T), Vt)
    t = U[:, 2]
    ret = np.eye(4)
    ret[:3, :3] = R
    ret[:3, 3] = t
    print(d)
    return ret

# Function from the original code, adapted to fit my project structure and needs.
def estimate_pose(matches: np.ndarray, idx1: np.ndarray, idx2: np.ndarray, K: np.ndarray, frame_1: Frame, frame_2: Frame, T_BS: np.ndarray) -> tuple :
    '''
    Estimate the pose between two frames using RANSAC on the fundamental matrix.

    Args:
        - matches: Nx2 array of matched points, where each row contains a pair of points (pt1, pt2).
        - idx1: Indices of matched keypoints in the first frame.
        - idx2: Indices of matched keypoints in the second frame.
        - K: Camera intrinsic matrix.

    Returns:
        - idx1_inliers: Indices of inlier keypoints in the first frame.
        - idx2_inliers: Indices of inlier keypoints in the second frame.
        - Rt: 4x4 numpy array representing the estimated pose (rotation and translation).
    '''
    logger.info("SLAM : Estimating pose")

    # Extract point pairs from matches
    pts1 = matches[:, 0]
    pts2 = matches[:, 1]

    # RANSAC to robustly estimate fundamental matrix
    model, inliers = ransac(
        (pts1, pts2),
        FundamentalMatrixTransform,
        min_samples=8,
        residual_threshold=0.01,
        max_trials=200
    )

    # Extract rotation and translation from fundamental matrix
    Rt = get_Rt(model.params)

    # Filter inlier matches
    idx1_inliers = idx1[inliers]
    idx2_inliers = idx2[inliers]

    # Compute camera pose relative to previous frame
    camera_pose = np.dot(Rt, frame_2.pose)
    # Transform to world coordinates using body-to-sensor transformation
    world_pose = transform_pose_to_world(camera_pose, T_BS)
    frame_1.pose = world_pose
    logger.debug(f"Estimated pose for frame {frame_1.id}:\n{frame_1.pose}")

    return idx1_inliers, idx2_inliers, Rt


# Function from the original code, except for the point tracking part.
def triangulate(idx1: np.ndarray, idx2: np.ndarray, frame_1: Frame, frame_2: Frame, mapp: Map) -> np.ndarray:
    logger.info("SLAM : Triangulating 3D coordinates")

    # Extract matched points in normalized coordinates
    pts1 = frame_1.pts[idx1]
    pts2 = frame_2.pts[idx2]
    
    pts4d = np.zeros((len(idx1), 4))

    # Get inverse poses for triangulation
    pose1 = np.linalg.inv(frame_1.pose)
    pose2 = np.linalg.inv(frame_2.pose)

    # Triangulate each point pair using linear triangulation
    for i, (pt1, pt2) in enumerate(zip(add_ones(pts1), add_ones(pts2))):
        # Build linear system for triangulation
        A = np.zeros((4, 4))

        # Fill matrix with projection equations
        A[0] = pt1[0] * pose1[2] - pose1[0]
        A[1] = pt1[1] * pose1[2] - pose1[1]
        A[2] = pt2[0] * pose2[2] - pose2[0]
        A[3] = pt2[1] * pose2[2] - pose2[1]

        # Solve using SVD
        _, _, vt = np.linalg.svd(A)

        # Solution is last row of V^T (smallest singular value)
        pts4d[i] = vt[3]

    # Normalize homogeneous coordinates and filter valid points
    pts4d /= pts4d[:, 3:]
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)
    logger.debug(f"Triangulated {np.sum(good_pts4d)} valid points out of {len(pts4d)}")

    # Point tracking and map update
    for i, pt in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
        logger.debug(f"Triangulated point {i}: {pt}")
        # Get descriptors for point matching
        descriptor_1 = frame_1.descriptors[idx1[i]]
        descriptor_2 = frame_2.descriptors[idx2[i]]
        
        # Search for existing points in the map
        existing_point_1 = mapp.find_existing_point(descriptor_1, frame_1, idx1[i])
        existing_point_2 = mapp.find_existing_point(descriptor_2, frame_2, idx2[i])
        
        if existing_point_1 is not None:
            # Update existing point position and add new observation
            mapp.update_point_position(existing_point_1, pt, frame_1, idx1[i])
            # Link with existing point for frame_2 if same point
            if existing_point_1 == existing_point_2:
                logger.debug(f"Point already exists in both frames: existing point ID = {existing_point_1.id}")
                existing_point_1.add_observation(frame_2, idx2[i])
                frame_2.point_indices[idx2[i]] = existing_point_1
            else:
                logger.debug("Point exists in frame_1 but not in frame_2, creating new point for frame_2")
                # Create new point for frame_2
                p = Point(pt, mapp)
                p.add_observation(frame_2, idx2[i])
                frame_2.point_indices[idx2[i]] = p
                logger.debug("Created new point for frame_2")

                
        elif existing_point_2 is not None:
            logger.debug(f"Point already exists in frame_2: existing point ID = {existing_point_2.id}")
            # Update existing point position and create new point for frame_1
            mapp.update_point_position(existing_point_2, pt, frame_2, idx2[i])
            p = Point(pt, mapp)
            p.add_observation(frame_1, idx1[i])
            frame_1.point_indices[idx1[i]] = p
            logger.debug("Created new point for frame_1")
            
        else:
            logger.debug("Point does not exist in either frame, creating new point")
            # Create new point for both frames
            p = Point(pt, mapp)
            p.add_observation(frame_1, idx1[i])
            p.add_observation(frame_2, idx2[i])
            frame_1.point_indices[idx1[i]] = p
            frame_2.point_indices[idx2[i]] = p
            logger.debug("Created new point for frame_1 and frame_2")

    logger.info(f"Triangulation finished, map now contains {len(mapp.points)} points")
    # Return the 3D points in homogeneous coordinates
    return pts4d

# Function from the original code.
def add_ones(x: np.ndarray) -> np.ndarray:
    # concatenates the original array x with the column of ones along the second axis (columns). 
    # This converts the N×2 array to an N×3 array where each point is represented 
    # in homogeneous coordinates as [x,y,1].
    return np.concatenate([x, np.ones((x.shape[0], 1))], axis=1)

# Function from the original code.
def denormalize(K: np.ndarray, pt: np.ndarray) -> tuple:
    """Denormalize a point from normalized coordinates to pixel coordinates using the camera intrinsic matrix K."""
    ret = np.dot(K, [pt[0], pt[1], 1.0])
    ret /= ret[2]
    return int(round(ret[0])), int(round(ret[1]))

def initialize_first_frame_pose(frame, T_BS):
    """Initialize the first frame's pose in world coordinates"""
    # Set first frame at origin in camera coordinates
    camera_pose = np.eye(4)
    
    # Transform to world coordinates
    world_pose = transform_pose_to_world(camera_pose, T_BS)
    frame.pose = world_pose
    logger.info("Initialized first frame pose in world coordinates")
    logger.debug(f"First frame pose:\n{frame.pose}")

def transform_pose_to_world(camera_pose, T_BS):
    """Transform camera pose to world pose"""
    # Transform from camera frame to body frame using inverse of body-to-sensor transformation
    T_BS_inv = np.linalg.inv(T_BS)
    
    # Apply transformation: camera_pose * T_BS_inv = body_pose
    body_pose = np.dot(camera_pose, T_BS_inv)
    
    # Assume body frame is world frame (no additional transformation needed)
    world_pose = body_pose
    
    return world_pose