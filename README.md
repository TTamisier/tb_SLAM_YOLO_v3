# TB_SLAM YOLO pour navigation autonome

## À propos du projet
Ce projet vise à développer un pipeline capable de reconstruire une carte 3D annotée à partir d'un flux vidéo monoculaire. Il combine deux technologies principales :

- **SLAM (Simultaneous Localization and Mapping)** pour estimer la trajectoire de la caméra et reconstruire l'environnement en 3D.
- **YOLO (You Only Look Once)** pour détecter les objets présents dans l'image.

Le système produit un nuage de points 3D enrichi de labels sémantiques, permettant de localiser les objets détectés dans l'espace.

## Structure du repo
- **docs/** : Documentation du projet
  - PV/ : Procès-verbaux lier au projet
  - CDC/ : Cahier des charges du projet (sources + PDF)
  - report/ : Rapport du projet (sources + PDF)
- **evaluation/** : Evaluation du système développé **WIP**
- **notbooks/** : Jupyter notebooks réalisés durant le projet
  - SLAM_validation.ipynb : Validation de toutes les étapes du SLAM
  - comparison_feature_extraction.ipynb : Comparaison entre l'extraction des points caractéristiques avec `goodFeaturesToTrack` et `detectAndCompute`
  - frontend_algorithms : implémentation des algorithmes frontend tel que décrit dans l'article [Understanding Visual SLAM for Robotics Perception](https://learnopencv.com/monocular-slam-in-python/#)
  - poc_1.ipynb : Proof of concept du couplage entre SLAM et YOLO
  - poc_2.ipynb : Proof of concept du couplage entre SLAM et YOLO avec tracking des points
- **src/** : Fichiers sources du projet
  - main.py : point d'entrée du système

## Installation

```
git clone https://gitlab.forge.hefr.ch/2425-tb-tom.tamisier/tb_slam-yolo-pour-navigation-autonome.git
cd tb_slam-yolo-pour-navigation-autonome/src
```

### Pré-requis 
- Python 3.10+
- OS Linux (ou WSL2 recommandé pour Windows), ça semble fonctionner sur windows mais le projet a été fait sur WSL 
- Conda (ou équivalent pour gérer les dépendances)

### Installation des dépendances
1. Créez un environnement conda
```
conda create -n slam_env python=3.10
```

2. installez `pytorch`
```
pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
```

3. installez les dépendances
```
conda install --yes --file requirements.txt
pip install -U g2o-python
```

### Télécharger les données EUROC
Le dataset EUROC qui a été utilisé pour ce projet peut être retrouvé ici : [lien](http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room2/V2_01_easy/) 

## Utilisation

1. Dans `Main.py`, changez le path de `frame_directory` à la ligne 186 pour y indiquer le chemin d'accès aux données sur votre machine
2. Dans `Main.py`, changez le path de `T_BS` à la ligne 201 pour y indiquer le chemin d'accès aux fichier `cam0/sensor.yaml` sur votre machine
3. Lancez la pipeline : 
    ```
    python main.py
    ```
4. A chaque fois que le programme est lancé, un nouveau dossier est créer dans le dossier "sessions". Celui-ci contient :
   - Les logs du déroulement du projet
   - L'association point 3D - label YOLO
   - Les points 3D après triangulation (raw) et les points 3D après le bundle adjustment (optimized)
   - Les poses de la caméra

Dès qu'une image du flux est traitée un export des données est fait, donc vous pouvez quitter l'application à tout moment et quand même avoir les fichiers dans le dossier "sessions"