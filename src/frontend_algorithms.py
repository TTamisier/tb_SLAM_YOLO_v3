import cv2
import numpy as np
from skimage.measure import ransac
from skimage.transform import FundamentalMatrixTransform
from classes import Frame

def extract_features(img : np.ndarray):
    '''
    Extract features from a given image with the ORB algorithm. 

    Args:
        - img: Input image in BGR format (as a numpy array).

    Returns:
        - kps: List of keypoints detected in the image.
        - desc: List of descriptors corresponding to the keypoints.
        - pts: Array of points in the image where keypoints were detected.
    '''
    orb = cv2.ORB_create()

    # Convert to grayscale
    gray_img = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    # Detection
    pts = cv2.goodFeaturesToTrack(gray_img, 8000, qualityLevel=0.01, minDistance=10)

    if pts is None:
        return np.array([]), None

    # Extraction
    kps = [cv2.KeyPoint(f[0][0], f[0][1], 20) for f in pts]
    kps, desc = orb.compute(gray_img, kps)

    return kps, desc, np.array([(kp.pt[0], kp.pt[1]) for kp in kps])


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
    # init matcher
    bf = cv2.BFMatcher(cv2.NORM_HAMMING)
    matches = bf.knnMatch(f1.descriptors, f2.descriptors, k=2)

    ret = []
    idx1, idx2 = [], []
    for m, n in matches:
        if m.distance < 0.75*n.distance:
            p1 = np.array(f1.pts[m.queryIdx])
            p2 = np.array(f2.pts[m.trainIdx])

            if np.linalg.norm((p1-p2)) < 0.1:
                # Keep idxs
                idx1.append(m.queryIdx)
                idx2.append(m.trainIdx)
                ret.append((p1, p2))
                pass

    if len(ret) < 8:
        print(f"Too few matches ({len(ret)}), skipping frame")
        return None, None, None

    ret = np.array(ret)
    idx1 = np.array(idx1)
    idx2 = np.array(idx2)


    return ret, idx1, idx2

def get_Rt(F : np.ndarray) -> np.ndarray:
    '''
    Compute the rotation and translation from the fundamental matrix F.

    Args:
        - F: Fundamental matrix (3x3 numpy array).

    Returns:
        - ret: 4x4 numpy array representing the pose (rotation and translation).
    '''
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

def estimate_pose(matches: np.ndarray, idx1: np.ndarray, idx2: np.ndarray, K: np.ndarray) -> tuple :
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
    # matches : Nx2 array of point pairs
    pts1 = matches[:, 0]
    pts2 = matches[:, 1]

    # RANSAC sur F
    model, inliers = ransac(
        (pts1, pts2),
        FundamentalMatrixTransform,
        min_samples=8,
        residual_threshold=0.01,
        max_trials=200
    )

    Rt = get_Rt(model.params)

    # Mise à jour des indices
    idx1_inliers = idx1[inliers]
    idx2_inliers = idx2[inliers]

    return idx1_inliers, idx2_inliers, Rt



def triangulate(pose1: np.ndarray, pose2: np.ndarray, pts1: np.ndarray, pts2: np.ndarray) -> np.ndarray:
    ret = np.zeros((pts1.shape[0], 4))

    pose1 = np.linalg.inv(pose1)
    pose2 = np.linalg.inv(pose2)

    # Loop through each pair of corresponding points
    for i, p in enumerate(zip(add_ones(pts1), add_ones(pts2))):
        # Initialize the matrix A to hold the linear equations
        A = np.zeros((4, 4))

        # Populate the matrix A with the equations derived from the projection matrices and the points
        A[0] = p[0][0] * pose1[2] - pose1[0]
        A[1] = p[0][1] * pose1[2] - pose1[1]
        A[2] = p[1][0] * pose2[2] - pose2[0]
        A[3] = p[1][1] * pose2[2] - pose2[1]

        # Perform SVD on A
        _, _, vt = np.linalg.svd(A)

        # The solution is the last row of V transposed (V^T), corresponding to the smallest singular value
        ret[i] = vt[3]

    # Return the 3D points in homogeneous coordinates
    return ret


def add_ones(x: np.ndarray) -> np.ndarray:
    # concatenates the original array x with the column of ones along the second axis (columns). 
    # This converts the N×2 array to an N×3 array where each point is represented 
    # in homogeneous coordinates as [x,y,1].
    return np.concatenate([x, np.ones((x.shape[0], 1))], axis=1)

def denormalize(K: np.ndarray, pt: np.ndarray) -> tuple:
    ret = np.dot(K, [pt[0], pt[1], 1.0])
    ret /= ret[2]
    return int(round(ret[0])), int(round(ret[1]))