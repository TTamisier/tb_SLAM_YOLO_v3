import cv2
import os
import numpy as np

from display import Display
from frontend_algorithms import Frame, denormalize, match_frames, compute_pose_and_triangulate
from pointmap import Map, Point
from utils_3d import export_pcd_to_ply, export_poses_to_ply
from yolo_detection import detect_objects
from backend_algorithms import bundle_adjustment_scipy

# Camera intrinsics
W, H = 640, 480
fx = 517.3
fy = 516.5
cx = 318.6
cy = 255.3
K = np.array([[fx, 0, cx], [0, fy, cy], [0, 0, 1]])


display = Display(W, H)
mapp = Map()


def is_inbounds(point, box, K):
    """
    Check if a 3D point is inside a 2D bounding box.
    Projects the 3D point to 2D image space using the camera intrinsics.
    """
    # Project 3D point to 2D
    x, y, z = point[:3]
    if z <= 0:  # Ignore points behind the camera
        return False
    u = int((x / z) * K[0, 0] + K[0, 2])
    v = int((y / z) * K[1, 1] + K[1, 2])

    # Check if the projected point is within the bounding box
    x1, y1, x2, y2 = box
    return x1 <= u <= x2 and y1 <= v <= y2

def add_points_to_map(pts4d, good_pts4d, idx1, idx2, f1, f2):
    """Add valid points to the map."""
    for i, p in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
        pt = Point(mapp, p)
        pt.add_observation(f1, idx1[i])
        pt.add_observation(f2, idx2[i])

        label1 = f1.keypoint_labels[idx1[i]]
        label2 = f2.keypoint_labels[idx2[i]]

        if label1 == label2 and label1 is not None:
            pt.add_detected_class(label1)
            print(f"[INFO] Point {pt.id} labeled as '{label1}'")


def draw_matches(img, idx1, idx2, f1, f2):
    """Draw matches between two frames."""
    for pt1, pt2 in zip(f1.pts[idx1], f2.pts[idx2]):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)
        cv2.circle(img, (u1, v1), 2, (77, 243, 255))
        cv2.line(img, (u1, v1), (u2, v2), (255, 0, 0))
        cv2.circle(img, (u2, v2), 2, (204, 77, 255))


def process_frame(img):
    """Process a single frame."""
    img = cv2.resize(img, (W, H))

    # Create frame + feature extraction
    frame = Frame(mapp, img, K)
    print(f"[INFO] Created Frame {frame.id}, {len(frame.kps)} keypoints")

    # YOLO detection
    detections = detect_objects(img)
    frame.associate_labels_with_keypoints(detections)
    labeled = sum(1 for l in frame.keypoint_labels if l is not None)
    print(f"[INFO] Frame {frame.id} has {labeled}/{len(frame.kps)} keypoints labeled")

    # if this is the first frame exit the processing
    if frame.id == 0:
        return

    # Get last and second to last frames in Map
    f1 = mapp.frames[-1]
    f2 = mapp.frames[-2]

    # Exit if there are no points
    if len(f1.pts) == 0 or len(f2.pts) == 0:
        return

    # 
    idx1, idx2, pts4d = compute_pose_and_triangulate(f1, f2, K)
    print(f"[INFO] Triangulated {len(pts4d)} points between Frame {f1.id} and Frame {f2.id}")
    if pts4d is None:
        return

    # boolean array of what frames are good (True)
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)

    # create a Point object for each good points and add where it was observed in frame 1 and frame 2
    add_points_to_map(pts4d, good_pts4d, idx1, idx2, f1, f2, detections)
    draw_matches(img, idx1, idx2, f1, f2)

    display.paint(img)


def main():
    frame_directory = "data/rgbd_dataset_freiburg1_xyz/rgb/"
    # frame_directory = "/mnt/c/Users/tomta/Documents/10-19_Travail/10_HEIA/Travail_Bachelor/Datasets/EUROC/V2_01_easy/mav0/cam0/data"
    files = os.listdir(frame_directory)
    files.sort()

    for frame in files[:50]:
        print(f"\n--------------  FRAME : {frame}  ----------------n")
        frame = cv2.imread(os.path.join(frame_directory, frame))
        if frame is not None:
            process_frame(frame)
        else:
            break


if __name__ == "__main__":
    main()

    print("Running Bundle Adjustment...")
    # bundle_adjustment_scipy(mapp, K)
    print("Bundle Adjustment done.")

    points_xyz = np.array([p.pt for p in mapp.points])
    poses = np.array([frame.pose for frame in mapp.frames])
    print(points_xyz)
    print(poses)
    export_pcd_to_ply(mapp.points, "exports")
    export_poses_to_ply(poses)