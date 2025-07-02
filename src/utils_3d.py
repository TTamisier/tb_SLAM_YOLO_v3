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

def export_pcd_to_ply(mapp_pts, path="", timestamp=""):
    """
    Exporte deux nuages de points Open3D avec couleurs selon classes détectées:
    - Un pour les coordonnées brutes (raw)
    - Un pour les coordonnées optimisées (optimized)

    mapp_pts: liste de Point (ayant coord4D, point3D_raw, point3D_optimized)
    """
    
    # Fonction helper pour créer un point cloud
    def create_point_cloud(positions, valid_points, suffix, timestamp):
        pcd = o3d.geometry.PointCloud()
        pcd.points = o3d.utility.Vector3dVector(positions)
        
        # Ajout des couleurs selon les labels
        colors = []
        for p in valid_points:
            label = getattr(p, 'final_label', None)
            if label:
                r, g, b = get_color_from_label(str(label))
                color = [r, g, b]
            else:
                color = [0, 1, 0]  # vert par défaut
            colors.append(color)
        pcd.colors = o3d.utility.Vector3dVector(np.array(colors))
        
        # Export
        filename = f"output_{suffix}_{timestamp}.ply"
        success = o3d.io.write_point_cloud(os.path.join(path, filename), pcd, write_ascii=True)
        if success:
            print(f"[PLY] Points {suffix} exportés sous {filename}")
        else:
            print(f"[PLY] Échec de l'export {suffix}.")
    
    # Export des coordonnées brutes
    valid_raw_points = [p for p in mapp_pts if p.point3D_raw is not None and not np.any(np.isnan(p.point3D_raw))]
    if valid_raw_points:
        raw_positions = np.array([p.point3D_raw for p in valid_raw_points])
        create_point_cloud(raw_positions, valid_raw_points, "raw", timestamp)
    else:
        print("[PLY] Aucun point brut valide à exporter.")
    
    # Export des coordonnées optimisées
    valid_optimized_points = [p for p in mapp_pts if p.point3D_optimized is not None and not np.any(np.isnan(p.point3D_optimized))]
    if valid_optimized_points:
        optimized_positions = np.array([p.point3D_optimized for p in valid_optimized_points])
        create_point_cloud(optimized_positions, valid_optimized_points, "optimized", timestamp)
    else:
        print("[PLY] Aucun point optimisé valide à exporter.")

def export_pcd_to_ply_separate(mapp_pts, raw_path, optimized_path, timestamp, index):
    """
    Exporte les nuages de points dans des dossiers séparés pour raw et optimized
    avec un fichier par itération
    """
    
    # Fonction helper pour créer un point cloud
    def create_point_cloud(positions, valid_points, suffix, path, timestamp, index):
        pcd = o3d.geometry.PointCloud()
        pcd.points = o3d.utility.Vector3dVector(positions)
        
        # Ajout des couleurs selon les labels
        colors = []
        for p in valid_points:
            label = getattr(p, 'final_label', None)
            if label:
                r, g, b = get_color_from_label(str(label))
                color = [r, g, b]
            else:
                color = [0, 1, 0]  # vert par défaut
            colors.append(color)
        pcd.colors = o3d.utility.Vector3dVector(np.array(colors))
        
        # Export avec index dans le nom
        filename = f"{index:03d}-points_{timestamp}.ply"
        success = o3d.io.write_point_cloud(os.path.join(path, filename), pcd, write_ascii=True)
        if success:
            print(f"[PLY] Points {suffix} exportés sous {filename}")
        else:
            print(f"[PLY] Échec de l'export {suffix}.")
    
    # Export des coordonnées brutes
    valid_raw_points = [p for p in mapp_pts if p.point3D_raw is not None and not np.any(np.isnan(p.point3D_raw))]
    if valid_raw_points:
        raw_positions = np.array([p.point3D_raw for p in valid_raw_points])
        create_point_cloud(raw_positions, valid_raw_points, "raw", raw_path, timestamp, index)
    else:
        print("[PLY] Aucun point brut valide à exporter.")
    
    # Export des coordonnées optimisées
    valid_optimized_points = [p for p in mapp_pts if p.point3D_optimized is not None and not np.any(np.isnan(p.point3D_optimized))]
    if valid_optimized_points:
        optimized_positions = np.array([p.point3D_optimized for p in valid_optimized_points])
        create_point_cloud(optimized_positions, valid_optimized_points, "optimized", optimized_path, timestamp, index)
    else:
        print("[PLY] Aucun point optimisé valide à exporter.")

def export_poses_to_ply_with_filename(pose_list, filepath):
    """Exporte les poses avec un nom de fichier personnalisé"""
    if pose_list[0].shape == (4, 4):
        positions = np.array([pose[:3, 3] for pose in pose_list])
    else:
        positions = np.array(pose_list)

    pcd = o3d.geometry.PointCloud()
    pcd.points = o3d.utility.Vector3dVector(positions)
    colors = np.zeros((positions.shape[0], 3))
    colors[:, 0] = 1  # rouge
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
    colors[:, 0] = 1  # rouge
    pcd.colors = o3d.utility.Vector3dVector(colors)

    filename = "poses_" + timestamp + ".ply"
    fullpath = os.path.join(path, filename)
    success = o3d.io.write_point_cloud(fullpath, pcd, write_ascii=True)
    if success:
        print(f"[PLY] Poses exportées sous {filename}")
    else:
        print("[PLY] Échec de l'export.")
