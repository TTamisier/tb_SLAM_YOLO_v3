import open3d as o3d
import os
import numpy as np
from datetime import datetime

def export_pcd_to_ply(mapp_pts, path=""):
    # Assume mapp_pts is a list of 3D points obtained from the previous code
    mapp_pts = np.array(mapp_pts)  # Convert to a NumPy array if it's not already

    # Create a PointCloud object
    pcd = o3d.geometry.PointCloud()

    # Convert the NumPy array to Open3D format
    pcd.points = o3d.utility.Vector3dVector(mapp_pts[:, :3])

    # Create an array of white colors
    colors = np.zeros((mapp_pts.shape[0], 3))
    colors[:, 1] = 1  # Set the green channel to 1
    # Assign the colors to the point cloud
    pcd.colors = o3d.utility.Vector3dVector(colors)

    filename = "output" + datetime.today().strftime('%m-%d-%H-%M-%S')

    ret = o3d.io.write_point_cloud(
        os.path.join(path, f"{filename}.ply"),
        pcd,
        write_ascii=True
    )
    if ret:
        print("Fichier PLY sauvegardé sous 'output.ply'")
    else:
        print("La sauvegarde du fichier PLY à échoué")
