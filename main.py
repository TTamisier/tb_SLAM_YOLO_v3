import cv2
import glob
from display import Display
from extractor import Frame, denormalize, match_frames, add_ones
import numpy as np
from pointmap import Map, Point
from utils import read_calibration_file, extract_intrinsic_matrix

# calib_file_path = "../data/data_odometry_gray/dataset/sequences/00/calib.txt"
# calib_lines = read_calibration_file(calib_file_path)
# K = extract_intrinsic_matrix(calib_lines, camera_id='P0')

# Camera intrinsics
W, H = 1920 // 2,  1080 // 2
# F = 270
F = 450
K = np.array([[F, 0, W // 2], [0, F, H // 2], [0, 0, 1]])


Kinv = np.linalg.inv(K)

display = Display(W, H)
mapp = Map()
mapp.create_viewer()

def triangulate(pose1, pose2, pts1, pts2):
    print(f"Triangulating {len(pts1)} point pairs")
    ret = np.zeros((pts1.shape[0], 4))
    pose1_inv = np.linalg.inv(pose1)
    pose2_inv = np.linalg.inv(pose2)
    
    for i, (p1, p2) in enumerate(zip(add_ones(pts1), add_ones(pts2))):
        A = np.zeros((4, 4))
        A[0] = p1[0] * pose1_inv[2] - pose1_inv[0]
        A[1] = p1[1] * pose1_inv[2] - pose1_inv[1]
        A[2] = p2[0] * pose2_inv[2] - pose2_inv[0]
        A[3] = p2[1] * pose2_inv[2] - pose2_inv[1]
        
        _, _, vt = np.linalg.svd(A)
        ret[i] = vt[-1]

    print(f"Triangulation complete. First few points: {ret[:3]}")
    return ret

def process_frame(img):
    print(f"\n=== Processing Frame ===")
    
    img = cv2.resize(img, (W, H))
    frame = Frame(mapp, img, K)
    
    print(f"Frame {frame.id} created with {len(frame.pts)} features")
    
    if frame.id == 0:
        print("First frame, skipping processing")
        return

    # Get frames
    f1 = mapp.frames[-1]  # current
    f2 = mapp.frames[-2]  # previous
    
    print(f"Matching frame {f1.id} with frame {f2.id}")
    print(f"Frame {f1.id}: {len(f1.pts)} features")
    print(f"Frame {f2.id}: {len(f2.pts)} features")
    
    # Check if frames have features
    if len(f1.pts) == 0 or len(f2.pts) == 0:
        print("ERROR: One frame has no features!")
        return
    
    idx1, idx2, Rt = match_frames(f1, f2)
    if Rt is None:
        print("No valid matches found")
        return
    
    print(f"Found {len(idx1)} good matches")
    print(f"Relative transformation Rt:\n{Rt}")

    # Update pose
    f1.pose = np.dot(Rt, f2.pose)
    print(f"Updated pose for frame {f1.id}:\n{f1.pose}")

    # Triangulate points
    pts4d = triangulate(f1.pose, f2.pose, f1.pts[idx1], f2.pts[idx2])
    
    # Normalize
    pts4d /= pts4d[:, 3:]
    print(f"Normalized points, first few: {pts4d[:3]}")

    # Filter good points
    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)
    num_good = np.sum(good_pts4d)
    print(f"Good points: {num_good}/{len(pts4d)}")

    # Add points to map
    points_added = 0
    for i, p in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
        pt = Point(mapp, p)
        pt.add_observation(f1, idx1[i])
        pt.add_observation(f2, idx2[i])
        points_added += 1

    print(f"Added {points_added} new 3D points to map")
    print(f"Total map state: {len(mapp.frames)} frames, {len(mapp.points)} points")

    # Visualization
    for pt1, pt2 in zip(f1.pts[idx1], f2.pts[idx2]):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)
        cv2.circle(img, (u1,v1), 2, (77, 243, 255))
        cv2.line(img, (u1,v1), (u2, v2), (255,0,0))
        cv2.circle(img, (u2, v2), 2, (204, 77, 255))
    
    # Display
    display.paint(img)
    mapp.display()
    mapp.display_image(img)
    
    print(f"=== Frame Processing Complete ===\n")

if __name__== "__main__":
    cap = cv2.VideoCapture("test_video_2.mp4")

    while cap.isOpened():
        print("Video opened:", cap.isOpened())
        ret, frame = cap.read()

        print("First frame read success:", ret)
        if ret:
            print("Frame shape:", frame.shape)
        else:
            print("Could not read frame — check video path or format")

        print("\n#################  [NEW FRAME]  #################\n")
        if ret == True:
            process_frame(frame)
        else:
            break
        
        if cv2.waitKey(1) & 0xFF == ord('q'):
            break
    
    # Release the capture and close any OpenCV windows
    cap.release()
    cv2.destroyAllWindows()