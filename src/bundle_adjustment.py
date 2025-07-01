import g2o
import numpy as np
from tqdm import tqdm

def bundle_adjustment(map_obj, fix_first_frame=True):
    optimizer = g2o.SparseOptimizer()
    solver = g2o.BlockSolverSE3(g2o.LinearSolverDenseSE3())
    solver = g2o.OptimizationAlgorithmLevenberg(solver)
    optimizer.set_algorithm(solver)

    cam = g2o.CameraParameters(1.0, (0, 0), 0)
    cam.set_id(0)
    optimizer.add_parameter(cam)

    # Ajout des frames (poses)
    for f in tqdm(map_obj.frames, desc="Ajout des poses", total=len(map_obj.frames)):
        pose = g2o.SE3Quat(f.pose[:3, :3], f.pose[:3, 3])
        v_se3 = g2o.VertexSE3Expmap()
        v_se3.set_id(f.id)
        v_se3.set_estimate(pose)
        v_se3.set_fixed(fix_first_frame and f.id == 0)
        optimizer.add_vertex(v_se3)

    point_id = 1000  # Décalage pour ne pas entrer en collision avec les poses

    # Ajout des points + observations
    for p in tqdm(map_obj.points, desc="Ajout des points", total=len(map_obj.points)):
        if len(p.observations) < 2:
            continue

        v_xyz = g2o.VertexPointXYZ()
        v_xyz.set_id(point_id)
        v_xyz.set_estimate(p.coord4D[:3])  # ou p.pt si tu utilises ce nom
        v_xyz.set_marginalized(True)
        optimizer.add_vertex(v_xyz)

        for f, idx in p.observations:
            if idx >= len(f.pts):
                continue  # sécurise contre des indices dépassés
            obs = f.pts[idx]
            edge = g2o.EdgeProjectXYZ2UV()
            edge.set_vertex(0, v_xyz)
            edge.set_vertex(1, optimizer.vertex(f.id))
            edge.set_measurement(obs)
            edge.set_information(np.identity(2))
            edge.set_parameter_id(0, 0)
            optimizer.add_edge(edge)

        point_id += 1

    print("[BA] Starting optimization with", len(optimizer.edges()), "edges...")
    optimizer.initialize_optimization()
    optimizer.optimize(10)

    # Mise à jour des poses
    for f in tqdm(map_obj.frames, desc="Mise à jour des poses", total=len(map_obj.frames)):
        est = optimizer.vertex(f.id).estimate()
        R = est.rotation().matrix()
        t = est.translation()
        f.pose[:3, :3] = R
        f.pose[:3, 3] = t

    # Mise à jour des points
    pid = 1000
    for p in tqdm(map_obj.points, desc="Mise à jour des points", total=len(map_obj.points)):
        if len(p.observations) < 2:
            continue
        est = optimizer.vertex(pid).estimate()
        # Utilisation de la méthode update_coordinates pour maintenir la cohérence
        new_coord4D = np.array([est[0], est[1], est[2], 1.0])  # Conversion en coordonnées homogènes
        p.update_coordinates(new_coord4D)
        pid += 1

    print("[BA] Optimization complete.")
