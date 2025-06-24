import open3d as o3d
import os
import numpy as np
from datetime import datetime
from collections import defaultdict
import hashlib
import colorsys

# Exemple simple de palette (ajuste si tu as plus de classes)
YOLO_CLASS_COLORS = {
    'person': [1, 0, 0],     # Rouge
    'chair': [0, 0, 1],      # Bleu
    'bottle': [1, 1, 0],     # Jaune
    'cup': [1, 0, 1],        # Magenta
    'tv': [0, 1, 1],         # Cyan
}

def get_color_from_label(label, saturation=0.65, lightness=0.5):
    """
    Génère une couleur RGB (0-1) agréable à partir du hash du label,
    en utilisant l'espace HSL (Hue-Saturation-Lightness).
    """
    hash_val = int(hashlib.sha256(label.encode()).hexdigest(), 16)
    hue = (hash_val % 360) / 360.0  # angle de teinte (0-1)

    # Conversion HSL → RGB
    r, g, b = colorsys.hls_to_rgb(hue, lightness, saturation)
    return r, g, b

def export_pcd_to_ply(mapp_pts, path=""):
    """
    Exporte un nuage de points Open3D avec couleurs selon classes détectées.

    mapp_pts: liste de Point (ayant coord4D)
    """
    # Assume mapp_pts contains homogeneous 4D vectors; convert to 3D by dividing by w
    positions = np.array([p.coord4D[:3] / p.coord4D[3] if p.coord4D[3] != 0 else p.coord4D[:3] for p in mapp_pts])
    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)

    # Optionally, add colors if available (e.g., p.cls)
    colors = []
    for p in mapp_pts:
        label = getattr(p, 'final_label', None)
        if label:
            r, g, b = get_color_from_label(str(label))
            color = [r, g, b]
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
