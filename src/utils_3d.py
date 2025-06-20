import open3d as o3d
import os
import numpy as np
from datetime import datetime
from collections import defaultdict

# Exemple simple de palette (ajuste si tu as plus de classes)
YOLO_CLASS_COLORS = {
    'person': [1, 0, 0],     # Rouge
    'chair': [0, 0, 1],      # Bleu
    'bottle': [1, 1, 0],     # Jaune
    'cup': [1, 0, 1],        # Magenta
    'tv': [0, 1, 1],         # Cyan
}

def get_color_for_label(label):
    return YOLO_CLASS_COLORS.get(label, [0, 1, 0])  # Vert par défaut

def export_pcd_to_ply(mapp_pts, path=""):
    """
    Exporte un nuage de points Open3D avec couleurs selon classes détectées.

    mapp_pts: liste de Point (ayant coord4D)
    """
    # Convert 4D homogeneous to 3D, handle division by zero
    positions = []
    for p in mapp_pts:
        w = p.coord4D[3] if p.coord4D.shape[0] > 3 else 1.0
        if w != 0:
            positions.append(p.coord4D[:3] / w)
        else:
            positions.append(p.coord4D[:3])
    positions = np.array(positions)
    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)

    # Optionally, add colors if available (e.g., p.cls)
    colors = []
    for p in mapp_pts:
        if hasattr(p, 'cls') and p.cls:
            color = get_color_for_label(p.cls[0])
        else:
            color = [0, 1, 0]  # vert par défaut
        colors.append(color)
    pcd.colors = o3d.utility.Vector3dVector(np.array(colors))

    filename = "output" + datetime.today().strftime('%m-%d-%H-%M-%S') + ".ply"
    success = o3d.io.write_point_cloud(os.path.join(path, filename), pcd, write_ascii=True)
    if success:
        print(f"[PLY] Points exportés sous {filename}")
    else:
        print("[PLY] Échec de l'export.")

def export_poses_to_ply(pose_list, path=""):
    if pose_list[0].shape == (4, 4):
        positions = np.array([pose[:3, 3] for pose in pose_list])
    else:
        positions = np.array(pose_list)

    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)
    colors = np.zeros((positions.shape[0], 3))
    colors[:, 0] = 1  # rouge
    pcd.colors = o3d.utility.Vector3dVector(colors)

    filename = "poses_" + datetime.today().strftime('%m-%d-%H-%M-%S') + ".ply"
    fullpath = os.path.join(path, filename)
    success = o3d.io.write_point_cloud(fullpath, pcd, write_ascii=True)
    if success:
        print(f"[PLY] Poses exportées sous {filename}")
    else:
        print("[PLY] Échec de l'export.")
