import logging
import cv2
import os
import time
import numpy as np
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from frontend_algorithms import extract_features, match_frames, estimate_pose, triangulate, add_ones, denormalize
from yolo import detect_objects
from classes import Point, Frame, Map
from utils_3d import export_pcd_to_ply, export_poses_to_ply
from display import Display
from bundle_adjustment import bundle_adjustment

logger = logging.getLogger(__name__)
logging.basicConfig(level=logging.INFO)

mapp = Map()

# Camera intrinsics
W, H = 640, 480
fx = 517.3
fy = 516.5
cx = 318.6
cy = 255.3
K = np.array([[fx, 0, cx], [0, fy, cy], [0, 0, 1]])

BA_FREQ = 25
ba_timer = 0

display = Display(W, H)

def extract_features_for_frame(image, frame):
    logger.info("SLAM : Extracting features")
    result = extract_features(image)
    if result is None or len(result) != 3:
        keypoints, descriptors, pts = [], None, np.array([])
    else:
        keypoints, descriptors, pts = result
    frame.keypoints = list(keypoints) if keypoints is not None else []
    frame.descriptors = descriptors

    frame.pts = np.dot(frame.Kinv, add_ones(pts).T).T[:, 0:2]

def detect_objects_for_frame(image, frame):
    logger.info("YOLO : Detecting objects in frame")
    bboxes = detect_objects(image)
    frame.bboxes = bboxes

def match_features_for_frame(frame_1, frame_2):
    logger.info("SLAM : Matching features")
    matches, idx1, idx2 = match_frames(frame_1, frame_2)

    return matches, idx1, idx2

def estimate_pose_for_frame(matches, idx1, idx2, frame_1, frame_2):
    logger.info("SLAM : Estimating Pose")
    idx1, idx2, Rt = estimate_pose(matches, idx1, idx2, K)
    frame_1.pose = np.dot(Rt, frame_2.pose)

    return idx1, idx2, Rt

def triangulate_for_frame(idx1, idx2, frame_1, frame_2):
    logger.info("SLAM : Triangulating 3D coordinates")
    pts4d = triangulate(frame_2.pose, frame_1.pose, frame_2.pts[idx2], frame_1.pts[idx1])

    pts4d /= pts4d[:, 3:]
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)

    for i, pt in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
        p = Point(pt, mapp)
        # Add observations for both frames using idx1 and idx2
        p.add_observation(frame_1, idx1[i])
        p.add_observation(frame_2, idx2[i])
        # Optionally, link the point to the frame's keypoint
        frame_1.point_indices[idx1[i]] = p
        frame_2.point_indices[idx2[i]] = p

    return pts4d

def draw_feature_matches(image, frame_1, frame_2, idx1, idx2):
    for pt1, pt2 in zip(frame_1.pts[idx1], frame_2.pts[idx2]):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)

        # cv2.circle(img, (u1,v1), 3, (0,255,0), 2)
        cv2.circle(image, (u1,v1), 2, (77, 243, 255))

        cv2.line(image, (u1,v1), (u2, v2), (255,0,0))
        cv2.circle(image, (u2, v2), 2, (204, 77, 255))

    display.paint(image)

def assign_objects_to_points(frame):
    if frame.keypoints is not None:
        for idx, kp in enumerate(frame.keypoints):
            # Keypoint coordinates
            if hasattr(kp, 'pt'):
                x, y = kp.pt
            else:
                x, y = kp[0], kp[1]
            for det in frame.bboxes:
                if point_in_bbox((x, y), det) and idx in frame.point_indices:
                    point = frame.point_indices[idx]
                    if det.class_id is not None:
                        point.labels.append(det.class_id)

def backend_algorithms():
    global ba_timer
    # SLAM : Bundle Adjustment
    if ba_timer == BA_FREQ:
        logger.info("SLAM : Running Bundle adjustment")
        bundle_adjustment(mapp)
        ba_timer = 0

    # SLAM : Loop Closure
    logger.info("SLAM : Running Loop closure")

    # SLAM : Optimization
    logger.info("SLAM : Running Map optimization")

    ba_timer += 1

def point_in_bbox(point, bbox):
    x, y = point
    x1, y1, x2, y2 = bbox.bbox
    return x1 <= x <= x2 and y1 <= y <= y2

def process_frame(image, image_path) -> None :
    image = cv2.resize(image, (W, H))
    frame = Frame(image_path, mapp, K)

    # SLAM : Extract features
    extract_features_for_frame(image, frame)
    
    # YOLO : Detect objects
    detect_objects_for_frame(image, frame)

    # Exit if first frame of stream
    if frame.id == 0:
        return

    frame_1 = mapp.frames[-1]
    frame_2 = mapp.frames[-2]

    # SLAM : Match features
    matches, idx1, idx2 = match_features_for_frame(frame_1, frame_2)

    if matches is None:
        return

    # SLAM : Estimate pose
    idx1, idx2, Rt = estimate_pose_for_frame(matches, idx1, idx2, frame_1, frame_2)

    # SLAM : Triangulation
    triangulate_for_frame(idx1, idx2, frame_1, frame_2)

    draw_feature_matches(image, frame_1, frame_2, idx1, idx2)

    # YOLO : Assign detected objects to points
    assign_objects_to_points(frame)

    backend_algorithms()



def main():
    frame_directory = "data/datasets/rgbd_dataset_freiburg1_xyz/rgb/"
    # frame_directory = "/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/data"
    logger.info(f"Using dataset {frame_directory}")

    files = os.listdir(frame_directory)
    files.sort()

    print(f"Found {len(files)} images in {frame_directory}")

    start_time = time.time()

    for img in files[:20]:
        frame = cv2.imread(os.path.join(frame_directory, img))
        if frame is not None:
            logger.info(f"Processing image {img}")
            process_frame(frame, img)
        else:
            break

    # Bundle adjustment final avant export
    logger.info("Running final bundle adjustment before export")
    bundle_adjustment(mapp)

    end_time = time.time()
    logger.info(f"Total execution time: {end_time - start_time:.2f} seconds")
    
    # Export après le bundle adjustment
    export_pcd_to_ply(mapp.points, "data/exports/point_clouds")
    export_poses_to_ply([f.pose for f in mapp.frames], "data/exports/poses")


if __name__ == "__main__":
    main()