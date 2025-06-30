import logging
import cv2
import os
import time
import numpy as np
import sys
import yaml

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

# Camera intrinsics for TUM dataset
# W, H = 640, 480
# fx = 517.3
# fy = 516.5
# cx = 318.6
# cy = 255.3

# Camera intrinsics for EuRoC dataset
W, H = 752, 480
fx = 458.654
fy = 457.296
cx = 367.215
cy = 248.375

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

def estimate_pose_for_frame(matches, idx1, idx2, frame_1, frame_2, T_BS):
    logger.info("SLAM : Estimating Pose")
    idx1, idx2, Rt = estimate_pose(matches, idx1, idx2, K)
    
    # Get the camera pose in camera coordinates
    camera_pose = np.dot(Rt, frame_2.pose)
    
    # Transform to world coordinates using T_BS
    world_pose = transform_pose_to_world(camera_pose, T_BS)
    frame_1.pose = world_pose

    return idx1, idx2, Rt

def triangulate_for_frame(idx1, idx2, frame_1, frame_2):
    logger.info("SLAM : Triangulating 3D coordinates")
    pts4d = triangulate(frame_2.pose, frame_1.pose, frame_2.pts[idx2], frame_1.pts[idx1])

    pts4d /= pts4d[:, 3:]
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)

    for i, pt in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
            
        # Vérifier si ce point existe déjà dans la map
        descriptor_1 = frame_1.descriptors[idx1[i]]
        descriptor_2 = frame_2.descriptors[idx2[i]]
        
        # Chercher dans les points existants
        existing_point_1 = mapp.find_existing_point(descriptor_1, frame_1, idx1[i])
        existing_point_2 = mapp.find_existing_point(descriptor_2, frame_2, idx2[i])
        
        if existing_point_1 is not None:
            # Point déjà existant trouvé pour frame_1
            mapp.update_point_position(existing_point_1, pt, frame_1, idx1[i])
            # Lier aussi frame_2 si c'est le même point
            if existing_point_1 == existing_point_2:
                existing_point_1.add_observation(frame_2, idx2[i])
                frame_2.point_indices[idx2[i]] = existing_point_1
            else:
                # Créer un nouveau point pour frame_2
                p = Point(pt, mapp)
                p.add_observation(frame_2, idx2[i])
                frame_2.point_indices[idx2[i]] = p
                
        elif existing_point_2 is not None:
            # Point déjà existant trouvé pour frame_2
            mapp.update_point_position(existing_point_2, pt, frame_2, idx2[i])
            # Créer un nouveau point pour frame_1
            p = Point(pt, mapp)
            p.add_observation(frame_1, idx1[i])
            frame_1.point_indices[idx1[i]] = p
            
        else:
            # Nouveau point - créer pour les deux frames
            p = Point(pt, mapp)
            p.add_observation(frame_1, idx1[i])
            p.add_observation(frame_2, idx2[i])
            frame_1.point_indices[idx1[i]] = p
            frame_2.point_indices[idx2[i]] = p

    return pts4d

def draw_feature_matches(image, frame_1, frame_2, idx1, idx2):
    for i, (pt1, pt2) in enumerate(zip(frame_1.pts[idx1], frame_2.pts[idx2])):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)

        # Couleur différente selon si le point est tracké ou nouveau
        point_1 = frame_1.point_indices.get(idx1[i])
        point_2 = frame_2.point_indices.get(idx2[i])
        
        if point_1 and point_1.track_length > 2:
            # Point tracké depuis plusieurs frames - couleur verte
            color_circle = (0, 255, 0)
            color_line = (0, 200, 0)
        else:
            # Nouveau point - couleur bleue
            color_circle = (77, 243, 255)
            color_line = (255, 0, 0)

        cv2.circle(image, (u1,v1), 2, color_circle)
        cv2.line(image, (u1,v1), (u2, v2), color_line)
        cv2.circle(image, (u2, v2), 2, color_circle)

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

def cleanup_old_points():
    """Supprime les points qui n'ont pas été observés depuis longtemps"""
    current_frame_id = len(mapp.frames) - 1
    points_to_remove = []
    
    for point in mapp.points:
        if not point.is_recently_observed(current_frame_id, max_frames_ago=5):
            points_to_remove.append(point)
    
    for point in points_to_remove:
        mapp.points.remove(point)
        logger.info(f"Removed old point {point.id} (not observed for {current_frame_id - max(obs[0].id for obs in point.observations)} frames)")
    
    if points_to_remove:
        logger.info(f"Cleaned up {len(points_to_remove)} old points")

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
    
    # Nettoyage des points obsolètes
    # cleanup_old_points()

    ba_timer += 1

def point_in_bbox(point, bbox):
    x, y = point
    x1, y1, x2, y2 = bbox.bbox
    return x1 <= x <= x2 and y1 <= y <= y2

def initialize_first_frame_pose(frame, T_BS):
    """Initialize the first frame's pose in world coordinates"""
    # First frame starts at origin in camera coordinates
    camera_pose = np.eye(4)
    
    # Transform to world coordinates
    world_pose = transform_pose_to_world(camera_pose, T_BS)
    frame.pose = world_pose
    logger.info("Initialized first frame pose in world coordinates")

def process_frame(image, image_path, T_BS) -> None :
    image = cv2.resize(image, (W, H))
    frame = Frame(image_path, mapp, K)

    # SLAM : Extract features
    extract_features_for_frame(image, frame)
    
    # YOLO : Detect objects
    detect_objects_for_frame(image, frame)

    # Initialize first frame pose in world coordinates
    if frame.id == 0:
        initialize_first_frame_pose(frame, T_BS)
        return

    frame_1 = mapp.frames[-1]
    frame_2 = mapp.frames[-2]

    # SLAM : Match features
    matches, idx1, idx2 = match_features_for_frame(frame_1, frame_2)

    if matches is None:
        return

    # SLAM : Estimate pose
    idx1, idx2, Rt = estimate_pose_for_frame(matches, idx1, idx2, frame_1, frame_2, T_BS)

    # SLAM : Triangulation
    triangulate_for_frame(idx1, idx2, frame_1, frame_2)

    draw_feature_matches(image, frame_1, frame_2, idx1, idx2)

    # YOLO : Assign detected objects to points
    assign_objects_to_points(frame)

    backend_algorithms()

def print_tracking_stats():
    """Affiche les statistiques de tracking des points"""
    total_points = len(mapp.points)
    tracked_points = [p for p in mapp.points if p.track_length > 1]
    long_tracked_points = [p for p in mapp.points if p.track_length > 3]
    
    logger.info(f"=== TRACKING STATISTICS ===")
    logger.info(f"Total points: {total_points}")
    logger.info(f"Tracked points (>1 frame): {len(tracked_points)} ({len(tracked_points)/total_points*100:.1f}%)")
    logger.info(f"Long tracked points (>3 frames): {len(long_tracked_points)} ({len(long_tracked_points)/total_points*100:.1f}%)")
    
    if tracked_points:
        avg_track_length = sum(p.track_length for p in tracked_points) / len(tracked_points)
        logger.info(f"Average track length: {avg_track_length:.1f} frames")
    
    logger.info(f"==========================")

def load_sensor_extrinsics(sensor_yaml_path):
    """Load camera extrinsics from sensor.yaml"""
    with open(sensor_yaml_path, 'r') as f:
        data = yaml.safe_load(f)
    
    # Extract T_BS matrix
    t_bs_data = data['T_BS']['data']
    T_BS = np.array(t_bs_data).reshape(4, 4)
    return T_BS

def transform_pose_to_world(camera_pose, T_BS):
    """Transform camera pose to world pose"""
    # camera_pose is in camera frame
    # T_BS transforms from body to sensor
    # T_BS_inv transforms from sensor to body
    T_BS_inv = np.linalg.inv(T_BS)
    
    # Transform: camera_pose * T_BS_inv = body_pose
    body_pose = np.dot(camera_pose, T_BS_inv)
    
    # If you have body-to-world transformation, apply it here
    # For now, assuming body frame is world frame
    world_pose = body_pose
    
    return world_pose

def main():
    frame_directory = "data/datasets/rgbd_dataset_freiburg1_xyz/rgb/"
    frame_directory = "/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/data"
    logger.info(f"Using dataset {frame_directory}")

    files = os.listdir(frame_directory)
    files.sort()

    print(f"Found {len(files)} images in {frame_directory}")

    start_time = time.time()

    T_BS = load_sensor_extrinsics("/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/sensor.yaml")

    for img in files[200:600]:
        frame = cv2.imread(os.path.join(frame_directory, img))
        if frame is not None:
            logger.info(f"Processing image {img}")
            process_frame(frame, img, T_BS)
        else:
            break

    # Afficher les statistiques de tracking
    print_tracking_stats()

    # Bundle adjustment final avant export
    logger.info("Running final bundle adjustment before export")
    bundle_adjustment(mapp)

    end_time = time.time()
    logger.info(f"Total execution time: {end_time - start_time:.2f} seconds")
    
    # Export après le bundle adjustment (poses are already in world coordinates)
    export_pcd_to_ply(mapp.points, "data/exports/point_clouds")
    export_poses_to_ply([f.pose for f in mapp.frames], "data/exports/poses")


if __name__ == "__main__":
    main()