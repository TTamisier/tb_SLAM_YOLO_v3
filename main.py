import cv2
from display import Display
from extractor import Frame, denormalize, match_frames, add_ones
import numpy as np
from pointmap import Map, Point

# Camera intrinsics
W, H = 1920 // 2,  1080 // 2
F = 450
K = np.array([[F, 0, W // 2], [0, F, H // 2], [0, 0, 1]])

display = Display(W, H)
mapp = Map()

def triangulate(pose1, pose2, pts1, pts2):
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

    return ret

def process_frame(img):
    img = cv2.resize(img, (W, H))
    frame = Frame(mapp, img, K)
    
    if frame.id == 0:
        return

    f1 = mapp.frames[-1]
    f2 = mapp.frames[-2]
    
    if len(f1.pts) == 0 or len(f2.pts) == 0:
        return
    
    idx1, idx2, Rt = match_frames(f1, f2)
    if Rt is None:
        return

    f1.pose = np.dot(Rt, f2.pose)

    pts4d = triangulate(f1.pose, f2.pose, f1.pts[idx1], f2.pts[idx2])
    pts4d /= pts4d[:, 3:]

    good_pts4d = (np.abs(pts4d[:, 3]) > 0.005) & (pts4d[:, 2] > 0)

    for i, p in enumerate(pts4d):
        if not good_pts4d[i]:
            continue
        pt = Point(mapp, p)
        pt.add_observation(f1, idx1[i])
        pt.add_observation(f2, idx2[i])

    # 2D display (CV2)
    for pt1, pt2 in zip(f1.pts[idx1], f2.pts[idx2]):
        u1, v1 = denormalize(K, pt1)
        u2, v2 = denormalize(K, pt2)
        cv2.circle(img, (u1,v1), 2, (77, 243, 255))
        cv2.line(img, (u1,v1), (u2, v2), (255,0,0))
        cv2.circle(img, (u2, v2), 2, (204, 77, 255))
    
    display.paint(img)

    # 3D viewer update → live !
    # mapp.display()

if __name__== "__main__":
    cap = cv2.VideoCapture("test_video_2.mp4")

    while cap.isOpened():
        ret, frame = cap.read()
        
        print("\n--------------  [NEW FRAME]  ----------------n")
        if ret:
            process_frame(frame)
        else:
            break
        
        # Optional : break with 'q' from CV2 window
        if cv2.waitKey(1) & 0xFF == ord('q'):
            break
    
    cap.release()
    cv2.destroyAllWindows()

    # Optional → if you want to keep the viewer open at the end :
    mapp.stop_viewer()
