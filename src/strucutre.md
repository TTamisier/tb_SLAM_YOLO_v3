project_root/
│
├── core/                 ← SLAM, frontend, backend
│   ├── slam.py           ← logique SLAM
│   ├── triangulation.py  ← pose/triangulation
│   ├── optimization.py   ← bundle adjustment
│   └── matching.py       ← matching et pose
│
├── io/
│   ├── loader.py         ← chargement des images et calibration
│   ├── visualizer.py     ← display 2D/3D
│   ├── exporter.py       ← export PLY
│   └── yolo.py           ← wrapper sur YOLO
│
├── data/                 ← dataset et outputs
│   ├── rgb/
│   ├── calib/
│   └── exports/
│
├── utils/
│   └── geometry.py       ← utils mathématiques (normalize, add_ones, etc.)
│
├── main.py
└── tests/
    └── test_slam.py
