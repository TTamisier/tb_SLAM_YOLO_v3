import cv2
import numpy as np
from skimage.measure import ransac
from skimage.transform import FundamentalMatrixTransform
# import g2o

IRt = np.eye(4)

class Matcher(object):
    def __init__(self):
        self.last = None

class Frame(object):
    def __init__(self, mapp, img, K):
        self.K = K
        self.Kinv = np.linalg.inv(self.K)
        self.pose = IRt

        self.id = len(mapp.frames)
        mapp.frames.append(self)

        pts, self.des, kps = extract_features(img)

        if self.des is not None:
            self.pts = normalize(self.Kinv, pts)
            self.kps = kps 

        self.keypoint_labels = [None] * len(self.kps)
    
    def associate_labels_with_keypoints(self, detections):
        """Associe une classe YOLO à chaque keypoint si elle est dans un bbox."""
        print(f"[INFO] Associating keypoints with YOLO detections for Frame {self.id}")
        self.keypoint_labels = [None] * len(self.kps)
        for i, kp in enumerate(self.kps):
            u, v = kp.pt
            for det in detections:
                x1, y1, x2, y2 = det["bbox"]
                if x1 <= u <= x2 and y1 <= v <= y2:
                    self.keypoint_labels[i] = det["class_label"]
                    # print(f"[INFO] Keypoint {i} assigned label '{det['class_label']}', bbox={det['bbox']}")
                    break  # first match is enough


def extractPose(F):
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
    print(f"[INFO] Fundamental matrix singular values: {d}")
    print(f"[INFO] Triangulated {len(ret)} points.")
    return ret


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
    kps, des = orb.compute(gray_img, kps)

    print("number of keypoints : ", len(kps))

    return np.array([(kp.pt[0], kp.pt[1]) for kp in kps]), des, kps

def match_frames(f1, f2, K):
    # init matcher
    bf = cv2.BFMatcher(cv2.NORM_HAMMING)
    matches = bf.knnMatch(f1.des, f2.des, k=2)

    # Lowe's ratio test
    ret = []
    idx1, idx2 = [], []
    for m, n in matches:
        if m.distance < 0.75*n.distance:
            p1 = f1.pts[m.queryIdx]
            p2 = f2.pts[m.trainIdx]
            
            # Distance test
            # dditional distance test, ensuring that the 
            # Euclidean distance between p1 and p2 is less than 0.1
            if np.linalg.norm((p1-p2)) < 0.1:
                # store indexes of keypoints
                idx1.append(m.queryIdx)
                idx2.append(m.trainIdx)
                # store the points
                ret.append((p1, p2))
                pass

    # need at least 8 matches to establish fundamental matrix
    if len(ret) < 8:
        print(f"Too few matches ({len(ret)}), skipping frame")
        return None, None, None
    
    print("Number of matches : ", len(ret))

    ret = np.array(ret)
    idx1 = np.array(idx1)
    idx2 = np.array(idx2)

    # fundamental matrix estimation
    # "inliers" is a boolean array of the matches that are not outliers
    model, inliers = ransac((ret[:, 0], 
                            ret[:, 1]), FundamentalMatrixTransform, 
                            min_samples=8, residual_threshold=0.005, 
                            max_trials=200)
    
    # Ignore outliers
    ret = ret[inliers]
    # get the R and T matrices 
    Rt = extractPose(model.params)

    return idx1[inliers], idx2[inliers], Rt

def add_ones(x):
    # concatenates the original array x with the column of ones along the second axis (columns). 
    # This converts the N×2 array to an N×3 array where each point is represented 
    # in homogeneous coordinates as [x,y,1].
    return np.concatenate([x, np.ones((x.shape[0], 1))], axis=1)

def normalize(Kinv, pts):
    # The inverse camera intrinsic matrix 𝐾 − 1 transforms 2D homogeneous points 
    # from pixel coordinates to normalized image coordinates. This transformation centers 
    # the points based on the principal point (𝑐𝑥 , 𝑐𝑦) and scales them 
    # according to the focal lengths 𝑓𝑥 and 𝑓𝑦, effectively mapping the points 
    # to a normalized coordinate system where the principal point becomes the origin and 
    # the distances are scaled by the focal lengths.
    return np.dot(Kinv, add_ones(pts).T).T[:, 0:2]
    # `[:, 0:2]` selects the first two columns of the resulting array, which are the normalized x and y coordinates.
    # `.T` transposes the result back to N x 3.

def denormalize(K, pt):
    ret = np.dot(K, [pt[0], pt[1], 1.0])
    ret /= ret[2]
    return int(round(ret[0])), int(round(ret[1]))

def triangulate(pose1, pose2, pts1, pts2):
    ret = np.zeros((pts1.shape[0], 4))
    pose1_inv = np.linalg.inv(pose1)
    pose2_inv = np.linalg.inv(pose2)
    
    for i, p in enumerate(zip(add_ones(pts1), add_ones(pts2))):
        A = np.zeros((4, 4))
        A[0] = p[0][0] * pose1_inv[2] - pose1_inv[0]
        A[1] = p[0][1] * pose1_inv[2] - pose1_inv[1]
        A[2] = p[1][0] * pose2_inv[2] - pose2_inv[0]
        A[3] = p[1][1] * pose2_inv[2] - pose2_inv[1]
        _, _, vt = np.linalg.svd(A)
        ret[i] = vt[3]

    return ret

def compute_pose_and_triangulate(f1, f2, K):
    """Match frames, compute pose, and triangulate points."""
    idx1, idx2, Rt = match_frames(f1, f2, K)
    
    if Rt is None:
        return None, None, None
        
    f1.pose = np.dot(f2.pose, Rt)
    pts4d = triangulate(f1.pose, f2.pose, f1.pts[idx1], f2.pts[idx2])
    pts4d /= pts4d[:, 3:]
    return idx1, idx2, pts4d
