"""
 ******************************************************************************
 * @file        : main.py
 * @brief       : Starting point of the app.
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
import os
import time
import numpy as np
import sys
import yaml

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from frontend_algorithms import extract_features, match_frames, estimate_pose, triangulate, denormalize, initialize_first_frame_pose
from yolo import detect_objects, assign_objects_to_points
from classes import Frame, Map
from display import Display
from bundle_adjustment import bundle_adjustment
from session_manager import SessionManager
from log_manager import logger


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

def draw_feature_matches(image, frame_1, frame_2, idx1, idx2):
    for i, (pt1, pt2) in enumerate(zip(frame_1.pts[idx1], frame_2.pts[idx2])):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)

        # Couleur différente selon si le point est tracké ou nouveau
        point_1 = frame_1.point_indices.get(idx1[i])        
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

def print_tracking_stats():
    """Affiche les statistiques de tracking des points"""
    total_points = len(mapp.points)
    tracked_points = [p for p in mapp.points if p.track_length > 1]
    long_tracked_points = [p for p in mapp.points if p.track_length > 3]
    
    logger.info("=== TRACKING STATISTICS ===")
    logger.info(f"Total points: {total_points}")
    logger.info(f"Tracked points (>1 frame): {len(tracked_points)} ({len(tracked_points)/total_points*100:.1f}%)")
    logger.info(f"Long tracked points (>3 frames): {len(long_tracked_points)} ({len(long_tracked_points)/total_points*100:.1f}%)")
    
    if tracked_points:
        avg_track_length = sum(p.track_length for p in tracked_points) / len(tracked_points)
        logger.info(f"Average track length: {avg_track_length:.1f} frames")
    
    logger.info("==========================")

def load_sensor_extrinsics(sensor_yaml_path):
    """Load camera extrinsics from sensor.yaml"""
    with open(sensor_yaml_path, 'r') as f:
        data = yaml.safe_load(f)
    
    # Extract T_BS matrix
    t_bs_data = data['T_BS']['data']
    T_BS = np.array(t_bs_data).reshape(4, 4)
    return T_BS

def exports(session_manager, mapp, index):
    """Exporte les données de la session à l'itération donnée"""
    # Export seulement si on a des données valides
    if len(mapp.points) > 0 and len(mapp.frames) > 0:
        logger.info(f"Exporting session data for iteration {index}...")
        session_manager.export_points(mapp.points, index=index)
        session_manager.export_poses([f.pose for f in mapp.frames], index=index)
        session_manager.export_point_labels(mapp, index=index)
        logger.info(f"Export completed for iteration {index}")
    else:
        logger.info(f"No valid data to export for iteration {index}")

def process_frame(image, image_path, T_BS) -> None :
    image = cv2.resize(image, (W, H))
    frame = Frame(image_path, mapp, K)

    # SLAM : Extract features
    extract_features(image, frame)
    
    # YOLO : Detect objects
    detect_objects(image, frame)

    # Initialize first frame pose in world coordinates
    if frame.id == 0:
        initialize_first_frame_pose(frame, T_BS)
        return

    # Get current and previous frame
    frame_1 = mapp.frames[-1]
    frame_2 = mapp.frames[-2]
    logger.info(f"Processing frame {frame.id} with previous frame {frame_2.id}")

    # SLAM : Match features
    matches, idx1, idx2 = match_frames(frame_1, frame_2)
    logger.info(f"Found {len(matches)} matches between frame {frame_1.id} and frame {frame_2.id}")

    if matches is None:
        logger.warning(f"Not enough matches found between frame {frame_1.id} and frame {frame_2.id}. Skipping pose estimation.")
        return

    # SLAM : Estimate pose
    idx1, idx2, Rt = estimate_pose(matches, idx1, idx2, K, frame_1, frame_2, T_BS)
    logger.info(f"Estimated pose for frame {frame.id} with {len(idx1)} inliers")
    logger.debug(f"Estimated Rt:\n{Rt}")

    # SLAM : Triangulation
    triangulate(idx1, idx2, frame_1, frame_2, mapp)

    draw_feature_matches(image, frame_1, frame_2, idx1, idx2)

    # YOLO : Assign detected objects to points
    assign_objects_to_points(frame)

    backend_algorithms()

def main():
    # Créer le gestionnaire de session
    session_manager = SessionManager()
    
    # frame_directory = "data/datasets/rgbd_dataset_freiburg1_xyz/rgb/"
    frame_directory = "/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/data"
    logger.info(f"Dataset source : {frame_directory}")

    files = os.listdir(frame_directory)
    files.sort()

    if not files:
        logger.error("No images found in the specified directory.")
        return
    else:
        logger.info(f"Processing {len(files)} images from {frame_directory}")

    start_time = time.time()

    # Load extrinsics for EUROC dataset
    T_BS = load_sensor_extrinsics("/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/sensor.yaml")

    # default to identity matrix if no extrinsics are provided
    # T_BS = np.eye(4)

    logger.debug(f"Using T_BS:\n{T_BS=}")

    for i, img in enumerate(files[:2]):
        frame = cv2.imread(os.path.join(frame_directory, img))
        if frame is not None:
            logger.info(f"Processing image {img}")
            process_frame(frame, img, T_BS)
            
            # Export seulement si on a au moins 2 frames (pour avoir des poses et points)
            if len(mapp.frames) >= 2:
                exports(session_manager, mapp, i)
        else:
            break

    # Afficher les statistiques de tracking
    print_tracking_stats()

    # Bundle adjustment final avant export
    logger.info("Running final bundle adjustment before export")
    bundle_adjustment(mapp)

    end_time = time.time()
    execution_time = end_time - start_time
    logger.info(f"Total execution time: {execution_time:.2f} seconds")
    
    session_manager.export_session_summary(mapp, execution_time)
    logger.info(f"Session complète exportée dans: {session_manager.session_dir}")


if __name__ == "__main__":
    main()