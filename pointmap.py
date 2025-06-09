from multiprocessing import Process, Queue
from draw import draw_camera, draw_points
import numpy as np
import cv2
import pypangolin as pangolin
import OpenGL.GL as gl

# Global map // 3D map visualization using pangolin
class Map(object):
    def __init__(self):
        self.frames = [] # camera frames [means camera pose]
        self.points = [] # 3D points of map
        self.state = None # variable to hold current state of the map and cam pose
        self.q = None # A queue for inter-process communication. | q for visualization process
        self.q_image = None
        
    def create_viewer(self):
        self.q = Queue() # q is initialized as a Queue
        self.q_image = Queue()

        # initializes the Parallel process with the `viewer_thread` function 
        p = Process(target=self.viewer_thread, args=(self.q,)) 
        p.daemon = True
        p.start()

    def viewer_thread(self, q):
        # `viewer_thread` takes the q as input
        # initializes the viz window
        self.viewer_init(1280, 720)
        # An infinite loop that continually refreshes the viewer
        while True:
            self.viewer_refresh(q)

    def viewer_init(self, w, h):
        print("Initializing Pangolin viewer...")
        pangolin.CreateWindowAndBind('Main', w, h)
        
        # Check OpenGL version
        print(f"OpenGL Version: {gl.glGetString(gl.GL_VERSION)}")
        print(f"OpenGL Vendor: {gl.glGetString(gl.GL_VENDOR)}")
        print(f"OpenGL Renderer: {gl.glGetString(gl.GL_RENDERER)}")
        
        gl.glEnable(gl.GL_DEPTH_TEST)

        # Sets up the camera - adjusted for better viewing of your scale
        self.scam = pangolin.OpenGlRenderState(
            pangolin.ProjectionMatrix(w, h, 420, 420, w//2, h//2, 0.1, 1000),
            # Position camera further back to see large-scale points
            pangolin.ModelViewLookAt(0, -50, -50, 0, 0, 0, 0, -1, 0))
        
        self.handler = pangolin.Handler3D(self.scam)
        self.dcam = pangolin.CreateDisplay()
        self.dcam.SetBounds(pangolin.Attach(0.0), pangolin.Attach(1.0),
                            pangolin.Attach(0.0), pangolin.Attach(1.0),
                            False)  # or True if you want aspect ratio lock
        self.dcam.SetHandler(self.handler)

        # image display
        width, height = 480, 270
        self.dimg = pangolin.Display('image')
        self.dimg.SetBounds(
            pangolin.Attach(0.0), pangolin.Attach(float(height / 768.)),
            pangolin.Attach(0.0), pangolin.Attach(float(width / 1024.)),
            float(1024 / 768.)
        )
        #self.dimg.SetLock(pangolin.Lock.LockLeft, pangolin.Lock.LockTop)

        self.texture = pangolin.GlTexture(width, height, gl.GL_RGB, False, 0, gl.GL_RGB, gl.GL_UNSIGNED_BYTE)
        self.image = np.ones((height, width, 3), 'uint8') * 255  # Start with white image
        print("Pangolin viewer initialized successfully")

    def viewer_refresh(self, q):
        width, height = 480, 270

        # Get latest state from queue
        if self.state is None or not q.empty():
            if not q.empty():
                self.state = q.get()
                print(f"Received state update: {len(self.state[0]) if self.state else 0} poses, {len(self.state[1]) if self.state else 0} points")
        
        # Clear buffers
        gl.glClear(gl.GL_COLOR_BUFFER_BIT | gl.GL_DEPTH_BUFFER_BIT)
        gl.glClearColor(0.0, 0.0, 0.0, 1.0)  # Black background
        self.dcam.Activate(self.scam)


        # camera trajectory line and color setup
        gl.glLineWidth(1)
        gl.glColor3f(0.0, 1.0, 0.0)
        #pangolin.DrawCameras(self.state[0])
        draw_camera(self.state[0])

        # 3d point cloud color setup
        gl.glPointSize(2)
        gl.glColor3f(1.0, 0.0, 0.0)
        #pangolin.DrawPoints(self.state[1])
        draw_points(self.state[1])

        
        # Show image
        if not self.q_image.empty():
            self.image = self.q_image.get()
            if self.image.ndim == 3:
                self.image = self.image[::-1, :, ::-1]
            else:
                self.image = np.repeat(self.image[::-1, :, np.newaxis], 3, axis=2)
            self.image = cv2.resize(self.image, (width, height))
        
        # Render image texture
        self.texture.Upload(self.image, gl.GL_RGB, gl.GL_UNSIGNED_BYTE)
        self.dimg.Activate()
        gl.glColor3f(1.0, 1.0, 1.0)
        self.texture.RenderToViewport()

        # Finish frame
        pangolin.FinishFrame()

    def display(self):
        if self.q is None:
            print("Warning: Display queue not initialized")
            return
            
        poses, pts = [], []
        
        # Collect poses
        for f in self.frames:
            poses.append(f.pose)

        # Collect points with scaling
        for p in self.points:
            # Scale down the points for better visualization
            scaled_pt = p.pt[:3] * 0.01  # Scale by 1/100
            pts.append(scaled_pt)
        
        print(f"[Map.display()] Sending {len(poses)} poses, {len(pts)} points to display queue")
        
        # Convert to numpy arrays
        poses_array = np.array(poses) if poses else np.array([]).reshape(0, 4, 4)
        pts_array = np.array(pts) if pts else np.array([]).reshape(0, 3)
        
        # Debug: print some data
        if len(poses) > 0:
            print(f"First pose translation: {poses[0][:3, 3]}")
        if len(pts) > 0:
            print(f"First few scaled points: {pts[:3]}")

        # Send to display queue
        self.q.put((poses_array, pts_array))

    def display_image(self, ip_image):
        if self.q_image is not None:
            self.q_image.put(ip_image)


class Point(object):
    def __init__(self, mapp, loc):
        self.frames = []
        self.pt = loc  # This should be [X, Y, Z, W] from triangulation
        self.idxs = []

        self.id = len(mapp.points)
        mapp.points.append(self)

    def add_observation(self, frame, idx):
        self.frames.append(frame)
        self.idxs.append(idx)