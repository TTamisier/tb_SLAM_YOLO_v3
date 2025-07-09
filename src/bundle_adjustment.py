"""
 ******************************************************************************
 * @file        : bundle_adjustment.py
 * @brief       : implementation of the backend algorithm "Bundle adjustment" for SLAM.
 * @author      : Tom Tamisier <tom.tamisier@edu.hefr.ch>
 * @date        : 4. July 2025
 ******************************************************************************
 * @copyright   : Copyright (c) 2022 HEIA-FR / ISC
 *                Haute école d'ingénierie et d'architecture de Fribourg
 *                Informatique et Systèmes de Communication
 * @attention   : SPDX-License-Identifier: MIT OR Apache-2.0
 ******************************************************************************
 * @details     : This function has been written in collaboration with ChatGPT.
"""
import g2o
import numpy as np
from tqdm import tqdm

def bundle_adjustment(map_obj, fix_first_frame=True):
    # Initialize the optimization framework
    optimizer = g2o.SparseOptimizer()
    solver = g2o.BlockSolverSE3(g2o.LinearSolverDenseSE3())
    solver = g2o.OptimizationAlgorithmLevenberg(solver)
    optimizer.set_algorithm(solver)

    # Add camera parameters (focal length, principal point, distortion)
    cam = g2o.CameraParameters(1.0, (0, 0), 0)
    cam.set_id(0)
    optimizer.add_parameter(cam)

    # Add camera poses as vertices to the optimization graph
    for f in tqdm(map_obj.frames, desc="Ajout des poses", total=len(map_obj.frames)):
        # Convert 4x4 pose matrix to SE3Quat format
        pose = g2o.SE3Quat(f.pose[:3, :3], f.pose[:3, 3])
        v_se3 = g2o.VertexSE3Expmap()
        v_se3.set_id(f.id)
        v_se3.set_estimate(pose)
        # Fix first frame to provide reference coordinate system
        v_se3.set_fixed(fix_first_frame and f.id == 0)
        optimizer.add_vertex(v_se3)

    # Use different ID range for points to avoid conflicts with pose IDs
    point_id = 1000

    # Add 3D points and their observations as edges
    for p in tqdm(map_obj.points, desc="Ajout des points", total=len(map_obj.points)):
        # Only include points observed in at least 2 frames for stability
        if len(p.observations) < 2:
            continue

        # Create vertex for 3D point
        v_xyz = g2o.VertexPointXYZ()
        v_xyz.set_id(point_id)
        v_xyz.set_estimate(p.coord4D[:3])  # Use the first 3 coordinates (x, y, z)
        v_xyz.set_marginalized(True)  # Marginalize points to reduce problem size
        optimizer.add_vertex(v_xyz)

        # Add observation edges connecting 3D points to camera poses
        for f, idx in p.observations:
            if idx >= len(f.pts):
                continue
            obs = f.pts[idx]
            # Create projection edge (3D point -> 2D image point)
            edge = g2o.EdgeProjectXYZ2UV()
            edge.set_vertex(0, v_xyz)  # 3D point vertex
            edge.set_vertex(1, optimizer.vertex(f.id))  # Camera pose vertex
            edge.set_measurement(obs)  # Observed 2D coordinates
            edge.set_information(np.identity(2))  # Information matrix (uncertainty)
            edge.set_parameter_id(0, 0)  # Reference to camera parameters
            optimizer.add_edge(edge)

        point_id += 1

    # Run the optimization to minimize reprojection error
    print("[BA] Starting optimization with", len(optimizer.edges()), "edges...")
    optimizer.initialize_optimization()
    optimizer.optimize(10)  # Run for 10 iterations

    # Extract optimized camera poses and update the map
    for f in tqdm(map_obj.frames, desc="Mise à jour des poses", total=len(map_obj.frames)):
        est = optimizer.vertex(f.id).estimate()
        R = est.rotation().matrix()
        t = est.translation()
        f.pose[:3, :3] = R  # Update rotation part
        f.pose[:3, 3] = t   # Update translation part

    # Extract optimized 3D point coordinates and update the map
    pid = 1000
    for p in tqdm(map_obj.points, desc="Mise à jour des points", total=len(map_obj.points)):
        if len(p.observations) < 2:
            continue
        est = optimizer.vertex(pid).estimate()
        # Convert to homogeneous coordinates and update point
        new_coord4D = np.array([est[0], est[1], est[2], 1.0])  # Conversion en coordonnées homogènes
        p.update_coordinates(new_coord4D)
        pid += 1

    print("[BA] Optimization complete.")