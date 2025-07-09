= Activités & tâches

== Objectif 1

=== Analyse
- *Analyse de la technologie SLAM* : Étudier le fonctionnement de l'algorithme SLAM monoculaire et analyser les principales implémentations existantes.
- *Analyse de la technologie YOLO* : Comprendre les principes de YOLO et comparer les différentes versions disponibles.
- *Analyse du couplage de SLAM/YOLO* : Identifier comment ces deux technologies peuvent interagir et examiner des projets ou solutions déjà existants.
- *Choix des algorithmes SLAM et YOLO* : Sélectionner les versions les plus adaptées aux objectifs du projet en identifiant leurs avantages et limitations.

=== Conceptualisation
- *Définition des scénarios de test* : Concevoir un environnement représentatif d'une application réelle du système. Ceci nous permet d'avoir une ground truth pour évaluer la reconstruction faite par SLAM.
- *Création du dataset vidéo* : Filmer, à l'aide d'une caméra monoculaire, des scènes correspondant au scénario afin de simuler les déplacements de l'agent mobile.  
- *Conceptualisation du système* : Définir l'architecture logicielle, les composants du système et les prérequis techniques nécessaires


=== Implémentation
- *Implémentation et évaluation de l'algorithme SLAM* : Implémenter un algorithme de SLAM monoculaire adapté au flux vidéo utilisé. Tester sa capacité à reconstruire l'environnement 3D avec une précision suffisante. 
- *Implémentation et évaluation de l'algorithme YOLO* : Mettre en place un système de détection d'objets basé sur un modèle YOLO. Évaluer la précision et la robustesse des détections en condition réelle.
- *Développement du prototype* : Combiner les implémentation de SLAM et YOLO pour avoir une première version fonctionnelle du système. 
- *Évaluation du système* : Tester le prototype dans le scénario définis selon les critères établis (précision de la reconstruction 3D et détection des objets).

// == Objectif 2

// === Analyse
// - *Analyse de YOLO-World* : Étudier le fonctionnement de YOLO-World pour la détection conditionnée par prompt textuel et comprendre comment l'intégrer dans le système existant.

// === Implémentation
// - *Extension du système* : Développer le deuxième prototype intégrant la détection par prompt textuel.
// - *Évaluation du système étendu* : Tester cette version dans les trois scénarios afin d'évaluer la qualité de détection et la précision du positionnement de l'objet ciblé.
// - *Prompt engineering* : Expérimenter différents prompts afin d'optimiser la détection de l'objet ciblé et d'améliorer les performances globales du système. 
