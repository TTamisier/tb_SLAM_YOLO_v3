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
cd tb_slam-yolo-pour-navigation-autonome
```

### Pré-requis
- [uv](https://docs.astral.sh/uv/getting-started/installation/) — il installe lui-même la bonne version de Python
- Python 3.10 ou 3.11 (`uv` s'en occupe via `.python-version`). **3.12+ n'est pas supporté** : `g2o-python` ne publie
  pas de wheels au-delà de cp311.
- Linux (ou WSL2 sur Windows) était l'environnement de développement ; macOS fonctionne aussi.
  Sur Linux, il faut la libraire SDL2 du système : `sudo apt install libsdl2-2.0-0`.
  Le viewer Open3D demande une glibc >= 2.31 (Ubuntu 20.04+).

### Installation des dépendances
Une seule commande — `uv` crée le venv, installe tout aux versions figées dans `uv.lock` :
```
uv sync
```

Les dépendances sont déclarées dans `pyproject.toml` (l'ancien `src/requirements.txt`, en
nomenclature conda, a été remplacé). `uv.lock` est versionné : il garantit un environnement
reproductible bit-à-bit.

Pour installer aussi de quoi faire tourner les notebooks (matplotlib, pandas, ipykernel) —
c'est le comportement par défaut — ou pour s'en passer :
```
uv sync --no-group notebooks
```

> **GPU / CUDA** : par défaut `torch` est installé depuis PyPI (CPU sur macOS, CUDA par défaut sur
> Linux). Pour une version CUDA spécifique, ajouter un index `[[tool.uv.index]]` dans `pyproject.toml`
> comme décrit dans la [doc uv sur PyTorch](https://docs.astral.sh/uv/guides/integration/pytorch/).

### Télécharger les données EUROC
Le dataset EUROC qui a été utilisé pour ce projet peut être retrouvé ici : [lien](http://robotics.ethz.ch/~asl-datasets/ijrr_euroc_mav_dataset/vicon_room2/V2_01_easy/) 

## Utilisation

1. Dans `Main.py`, changez le path de `frame_directory` à la ligne 186 pour y indiquer le chemin d'accès aux données sur votre machine
2. Dans `Main.py`, changez le path de `T_BS` à la ligne 201 pour y indiquer le chemin d'accès aux fichier `cam0/sensor.yaml` sur votre machine
3. Lancez la pipeline depuis la racine du projet :
    ```
    uv run python src/main.py
    ```
    (`uv run` synchronise l'environnement au besoin avant de lancer — pas d'activation de venv à faire.)

    Les tests s'exécutent avec :
    ```
    uv run pytest
    ```
4. A chaque fois que le programme est lancé, un nouveau dossier est créer dans le dossier "sessions". Celui-ci contient :
   - Les logs du déroulement du projet
   - L'association point 3D - label YOLO
   - Les points 3D après triangulation (raw) et les points 3D après le bundle adjustment (optimized)
   - Les poses de la caméra

Dès qu'une image du flux est traitée un export des données est fait, donc vous pouvez quitter l'application à tout moment et quand même avoir les fichiers dans le dossier "sessions"