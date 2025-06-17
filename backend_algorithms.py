import numpy as np

from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as R


ITERATIONS = 20

def bundle_adjustment_scipy(mapp, K):
    points_3d = []
    camera_params = []
    camera_indices = []
    point_indices = []
    points_2d = []

    frame_id_map = {f: i for i, f in enumerate(mapp.frames)}
    point_id_map = {p: i for i, p in enumerate(mapp.points)}

    for i, frame in enumerate(mapp.frames):
        R_vec = R.from_matrix(frame.pose[:3, :3]).as_rotvec()
        t = frame.pose[:3, 3]
        camera_params.append(np.hstack([R_vec, t]))

    for j, point in enumerate(mapp.points):
        points_3d.append(point.pt[:3])
        for frame, idx in point.observations:
            u, v = frame.kps[idx].pt
            camera_indices.append(frame_id_map[frame])
            point_indices.append(j)
            points_2d.append([u, v])

    camera_params = np.array(camera_params)
    points_3d = np.array(points_3d)
    camera_indices = np.array(camera_indices)
    point_indices = np.array(point_indices)
    points_2d = np.array(points_2d)

    def project(points, camera_params):
        rvecs = camera_params[:, :3]
        tvecs = camera_params[:, 3:6]
        projs = []
        for p, rvec, tvec in zip(points, rvecs, tvecs):
            Rm = R.from_rotvec(rvec).as_matrix()
            X_cam = Rm @ p.T + tvec
            x = X_cam[0] / X_cam[2]
            y = X_cam[1] / X_cam[2]
            u = K[0, 0] * x + K[0, 2]
            v = K[1, 1] * y + K[1, 2]
            projs.append([u, v])
        return np.array(projs)

    def fun(params, n_cameras, n_points, camera_indices, point_indices, points_2d):
        cam_params = params[:n_cameras * 6].reshape((n_cameras, 6))
        pts_3d = params[n_cameras * 6:].reshape((n_points, 3))
        pts_proj = []

        for cam_idx, pt_idx in zip(camera_indices, point_indices):
            rvec = cam_params[cam_idx, :3]
            tvec = cam_params[cam_idx, 3:]
            pt = pts_3d[pt_idx]
            Rm = R.from_rotvec(rvec).as_matrix()
            X = Rm @ pt + tvec
            x = X[0] / X[2]
            y = X[1] / X[2]
            u = K[0, 0] * x + K[0, 2]
            v = K[1, 1] * y + K[1, 2]
            pts_proj.append([u, v])

        return (np.array(pts_proj) - points_2d).ravel()

    x0 = np.hstack((camera_params.ravel(), points_3d.ravel()))

    res = least_squares(
        fun, x0, verbose=2, x_scale='jac', ftol=1e-4, method='trf',
        args=(len(camera_params), len(points_3d), camera_indices, point_indices, points_2d),
        max_nfev=ITERATIONS
    )

    opt_params = res.x
    camera_params = opt_params[:len(camera_params) * 6].reshape((len(camera_params), 6))
    points_3d = opt_params[len(camera_params) * 6:].reshape((len(points_3d), 3))

    # Mise à jour dans mapp
    for i, frame in enumerate(mapp.frames):
        R_opt = R.from_rotvec(camera_params[i, :3]).as_matrix()
        t_opt = camera_params[i, 3:]
        pose = np.eye(4)
        pose[:3, :3] = R_opt
        pose[:3, 3] = t_opt
        frame.pose = pose

    for i, p in enumerate(mapp.points):
        p.pt[:3] = points_3d[i]
