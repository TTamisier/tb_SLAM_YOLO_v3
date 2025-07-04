"""
 ******************************************************************************
 * @file        : utils_3d.py
 * @brief       : Implementation of the 3D utilities for the project.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This file has been written by the student with the help of 
 *                ChatGPT for debugging and good practices recommendations.
"""

import open3d as o3d
import os
import numpy as np
import hashlib
import colorsys

# Simple palette for the classes
YOLO_CLASS_COLORS = {
    'person': [1, 0, 0],     # Rouge
    'chair': [0, 0, 1],      # Bleu
    'bottle': [1, 1, 0],     # Jaune
    'cup': [1, 0, 1],        # Magenta
    'tv': [0, 1, 1],         # Cyan
}

def get_color_from_label(label, saturation=0.65, lightness=0.5):
    """
    Generate a RGB color (0-1) from the label hash,
    using the HSL (Hue-Saturation-Lightness) space.
    """
    hash_val = int(hashlib.sha256(label.encode()).hexdigest(), 16)
    hue = (hash_val % 360) / 360.0  # hue angle (0-1)

    # Conversion HSL -> RGB
    r, g, b = colorsys.hls_to_rgb(hue, lightness, saturation)
    return r, g, b

def export_pcd_to_ply(mapp_pts, path="", timestamp=""):
    """
    Export two Open3D point clouds with colors according to detected classes:
    - One for the raw coordinates (raw)
    - One for the optimized coordinates (optimized)

    mapp_pts: liste de Point (ayant coord4D, point3D_raw, point3D_optimized)
    """
    
    # Helper function to create a point cloud
    def create_point_cloud(positions, valid_points, suffix, timestamp):
        pcd = o3d.geometry.PointCloud()
        pcd.points = o3d.utility.Vector3dVector(positions)
        
        # Add colors according to the labels
        colors = []
        for p in valid_points:
            label = getattr(p, 'final_label', None)
            if label:
                r, g, b = get_color_from_label(str(label))
                color = [r, g, b]
            else:
                color = [0, 1, 0]  # green by default
            colors.append(color)
        pcd.colors = o3d.utility.Vector3dVector(np.array(colors))
        
        # Export
        filename = f"output_{suffix}_{timestamp}.ply"
        success = o3d.io.write_point_cloud(os.path.join(path, filename), pcd, write_ascii=True)
        if success:
            print(f"[PLY] Points {suffix} exportés sous {filename}")
        else:
            print(f"[PLY] Échec de l'export {suffix}.")
    
    # Export the raw coordinates
    valid_raw_points = [p for p in mapp_pts if p.point3D_raw is not None and not np.any(np.isnan(p.point3D_raw))]
    if valid_raw_points:
        raw_positions = np.array([p.point3D_raw for p in valid_raw_points])
        create_point_cloud(raw_positions, valid_raw_points, "raw", timestamp)
    else:
        print("[PLY] Aucun point brut valide à exporter.")
    
    # Export the optimized coordinates
    valid_optimized_points = [p for p in mapp_pts if p.point3D_optimized is not None and not np.any(np.isnan(p.point3D_optimized))]
    if valid_optimized_points:
        optimized_positions = np.array([p.point3D_optimized for p in valid_optimized_points])
        create_point_cloud(optimized_positions, valid_optimized_points, "optimized", timestamp)
    else:
        print("[PLY] Aucun point optimisé valide à exporter.")

def export_pcd_to_ply_separate(mapp_pts, raw_path, optimized_path, timestamp, index):
    """
    Export the point clouds in separate directories for raw and optimized
    with a file per iteration
    """
    
    # Helper function to create a point cloud
    def create_point_cloud(positions, valid_points, suffix, path, timestamp, index):
        pcd = o3d.geometry.PointCloud()
        pcd.points = o3d.utility.Vector3dVector(positions)
        
        # Add
        colors = []
        for p in valid_points:
            label = getattr(p, 'final_label', None)
            if label:
                r, g, b = get_color_from_label(str(label))
                color = [r, g, b]
            else:
                color = [0, 1, 0]  # green by default
            colors.append(color)
        pcd.colors = o3d.utility.Vector3dVector(np.array(colors))
        
        # Export with index in the name
        filename = f"{index:03d}-points_{timestamp}.ply"
        success = o3d.io.write_point_cloud(os.path.join(path, filename), pcd, write_ascii=True)
        if success:
            print(f"[PLY] Points {suffix} exportés sous {filename}")
        else:
            print(f"[PLY] Échec de l'export {suffix}.")
    
    # Export the raw coordinates
    valid_raw_points = [p for p in mapp_pts if p.point3D_raw is not None and not np.any(np.isnan(p.point3D_raw))]
    if valid_raw_points:
        raw_positions = np.array([p.point3D_raw for p in valid_raw_points])
        create_point_cloud(raw_positions, valid_raw_points, "raw", raw_path, timestamp, index)
    else:
        print("[PLY] Aucun point brut valide à exporter.")
    
    # Export the optimized coordinates
    valid_optimized_points = [p for p in mapp_pts if p.point3D_optimized is not None and not np.any(np.isnan(p.point3D_optimized))]
    if valid_optimized_points:
        optimized_positions = np.array([p.point3D_optimized for p in valid_optimized_points])
        create_point_cloud(optimized_positions, valid_optimized_points, "optimized", optimized_path, timestamp, index)
    else:
        print("[PLY] Aucun point optimisé valide à exporter.")

def export_poses_to_ply_with_filename(pose_list, filepath):
    """Export the poses with a custom filename"""
    if pose_list[0].shape == (4, 4):
        positions = np.array([pose[:3, 3] for pose in pose_list])
    else:
        positions = np.array(pose_list)

    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)
    colors = np.zeros((positions.shape[0], 3))
    colors[:, 0] = 1  # red
    pcd.colors = o3d.utility.Vector3dVector(colors)

    success = o3d.io.write_point_cloud(filepath, pcd, write_ascii=True)
    if success:
        print(f"[PLY] Poses exportées sous {os.path.basename(filepath)}")
    else:
        print("[PLY] Échec de l'export des poses.")

def export_poses_to_ply(pose_list, path="", timestamp=""):
    if pose_list[0].shape == (4, 4):
        positions = np.array([pose[:3, 3] for pose in pose_list])
    else:
        positions = np.array(pose_list)

    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)
    colors = np.zeros((positions.shape[0], 3))
    colors[:, 0] = 1  # red
    pcd.colors = o3d.utility.Vector3dVector(colors)

    filename = "poses_" + timestamp + ".ply"
    fullpath = os.path.join(path, filename)
    success = o3d.io.write_point_cloud(fullpath, pcd, write_ascii=True)
    if success:
        print(f"[PLY] Poses exportées sous {filename}")
    else:
        print("[PLY] Échec de l'export.")
