import cv2
import numpy as np
from skimage.measure import ransac
from skimage.transform import FundamentalMatrixTransform

def extract_features(img):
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


def match_frames(f1, f2):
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


def estimate_pose(frame1, frame2, matches, K):
    pts1 = np.float32([frame1.keypoints[m.queryIdx].pt for m in matches])
    pts2 = np.float32([frame2.keypoints[m.trainIdx].pt for m in matches])

    F, inliers = cv2.findFundamentalMat(pts1, pts2, cv2.FM_RANSAC)

    # Extract the inliers (selon Le Chat de Mistral)
    pts1_inliers = pts1[inliers.ravel() == 1]
    pts2_inliers = pts2[inliers.ravel() == 1]

    # Compute the Essential matrix using the camera's intrinsic parameters
    E = K.T @ F @ K

    _, R, t, mask = cv2.recoverPose(E, pts1_inliers, pts2_inliers, K)
    t = t.flatten()

    Rt = np.eye(4)
    Rt[:3, :3] = R
    Rt[:3, 3] = t

    return Rt

def estimate_pose_2(matches, idx1, idx2):

    model, inliers = ransac((matches[:, 0], 
                            matches[:, 1]), FundamentalMatrixTransform, 
                            min_samples=8, residual_threshold=0.005, 
                            max_trials=200)
    
    
    matches = matches[inliers]
    Rt = get_Rt(model.params)

    return idx1[inliers], idx2[inliers], Rt


def get_Rt(F):
    W = np.mat([[0,-1,0],[1,0,0],[0,0,1]])
    U,d,Vt = np.linalg.svd(F)
    assert np.linalg.det(U) > 0
    if np.linalg.det(Vt) < 0:
        Vt *= -1
    R = np.dot(np.dot(U, W), Vt)
    if np.sum(R.diagonal()) < 0:
        R = np.dot(np.dot(U, W.T), Vt)
    t = U[:, 2]
    Rt = np.eye(4)
    Rt[:3, :3] = R
    Rt[:3, 3] = t
    print(f"[INFO] Fundamental matrix singular values: {d}")
    print(f"[INFO] Triangulated {len(Rt)} points.")
    return Rt


def triangulate(pose1, pose2, pts1, pts2):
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


def add_ones(x):
    # concatenates the original array x with the column of ones along the second axis (columns). 
    # This converts the N×2 array to an N×3 array where each point is represented 
    # in homogeneous coordinates as [x,y,1].
    return np.concatenate([x, np.ones((x.shape[0], 1))], axis=1)

def denormalize(K, pt):
    ret = np.dot(K, [pt[0], pt[1], 1.0])
    ret /= ret[2]
    return int(round(ret[0])), int(round(ret[1]))