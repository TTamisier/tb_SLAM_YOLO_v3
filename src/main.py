import logging
import cv2
import os
import numpy as np


import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from frontend_algorithms import extract_features, match_frames, estimate_pose, triangulate, estimate_pose_2, add_ones, denormalize
from yolo import detect_objects
from classes import Point, Frame, Map
from utils_3d import export_pcd_to_ply
from display import Display

logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)

def process_frame(image, image_path) -> None :
    image = cv2.resize(image, (W, H))
    frame = Frame(image_path, mapp, K)

    # SLAM : Extract features
    logger.info("SLAM : Extracting features")
    keypoints, descriptors, pts = extract_features(image)
    frame.keypoints = keypoints
    frame.descriptors = descriptors

    frame.pts = np.dot(frame.Kinv, add_ones(pts).T).T[:, 0:2]
    
    # YOLO : Detect objects
    logger.info("YOLO : Detecting objects in frame")
    bboxes = detect_objects(image)
    frame.bboxes = bboxes

    # Exit if first frame of stream
    if frame.id == 0:
        return

    # SLAM : Match features
    logger.info("SLAM : Matching features")
    frame_1 = mapp.frames[-1]
    frame_2 = mapp.frames[-2]
    matches, idx1, idx2 = match_frames(frame_1, frame_2)

    if matches is None:
        return

    # SLAM : Estimate pose
    logger.info("SLAM : Estimating Pose")
    # Rt = estimate_pose(frame_1, frame_2, matches, K)
    # frame_1.pose = np.dot(frame_2.pose, Rt)

    idx1, idx2, Rt = estimate_pose_2(matches, idx1, idx2)
    frame_1.pose = np.dot(frame_2.pose, Rt)

    # SLAM : Triangulation
    logger.info("SLAM : Triangulating 3D coordinates")
    pts1 = np.array([frame_1.keypoints[i].pt for i in idx1], dtype=np.float32)
    pts2 = np.array([frame_2.keypoints[i].pt for i in idx2], dtype=np.float32)
    pts4d = triangulate(frame_1.pose, frame_2.pose, pts1, pts2)
    pts3d = pts4d[:, :3] / pts4d[:, 3, np.newaxis]
    print(len(pts3d))

    for idx, pt in enumerate(pts4d):
        p = Point(pt, mapp)
        # Add observations for both frames using idx1 and idx2
        p.add_observation(frame_1, idx1[idx])
        p.add_observation(frame_2, idx2[idx])
        # Optionally, link the point to the frame's keypoint
        frame_1.point_indices[idx1[idx]] = p
        frame_2.point_indices[idx2[idx]] = p

    
    for pt1, pt2 in zip(frame_1.pts[idx1], frame_2.pts[idx2]):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)

        # cv2.circle(img, (u1,v1), 3, (0,255,0), 2)
        cv2.circle(image, (u1,v1), 2, (77, 243, 255))

        cv2.line(image, (u1,v1), (u2, v2), (255,0,0))
        cv2.circle(image, (u2, v2), 2, (204, 77, 255))

    display.paint(image)

    # SLAM : Bundle Adjustment
    logger.info("SLAM : Running Bundle adjustment")

    # SLAM : Loop Closure
    logger.info("SLAM : Running Loop closure")

    # SLAM : Optimization
    logger.info("SLAM : Running Map optimization")

    pass

mapp = Map()

# Camera intrinsics
W, H = 640, 480
fx = 517.3
fy = 516.5
cx = 318.6
cy = 255.3
K = np.array([[fx, 0, cx], [0, fy, cy], [0, 0, 1]])

display = Display(W, H)


def main():
    # Define dataset path
    frame_directory = "data/datasets/rgbd_dataset_freiburg1_xyz/rgb/"
    logger.info(f"Using dataset {frame_directory}")

    files = os.listdir(frame_directory)
    files.sort()

    for img in files[:200]:
        frame = cv2.imread(os.path.join(frame_directory, img))
        if frame is not None:
            logger.info(f"Processing image {img}")
            process_frame(frame, img)
        else:
            break

    export_pcd_to_ply(mapp.points, "data/exports/point_clouds")

if __name__ == "__main__":
    main()