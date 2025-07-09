= Évolution possible et futurs travaux
Cette section discute des améliorations potentielles du système ainsi que des pistes de développement pour enrichir et généraliser le prototype.

== Améliorations du système existant

=== Évaluation rigoureuse du pipeline SLAM + YOLO
Le système actuel ne bénéficie pas encore d'une évaluation complète. Une évolution nécessaire consisterait à définir une méthodologie de test permettant de mesurer :

- la précision de la reconstruction géométrique (via la ground truth 3D des datasets comme EUROC) ;
- la qualité des détections YOLO (mAP, recall, précision, etc.) ;
- la cohérence spatiale des annotations sémantiques dans l'environnement reconstruit.

Une attention particulière devrait être portée à l'analyse de la complémentarité entre SLAM et YOLO, en étudiant par exemple l'influence de la qualité des détections sur la précision de l'annotation 3D.

=== Migration vers une implémentation SLAM optimisée
Le module SLAM actuel, basé sur une version pédagogique (type pySLAM), présente des limites de performance, notamment en termes de robustesse en environnement difficile et d'efficacité en temps réel. L'intégration d'une implémentation plus robuste telle que *SLAM3R*, *MAST3R* ou *ORB-SLAM3* permettrait :
- une meilleure densité de reconstruction ;
- un suivi plus stable de la caméra ;
- une compatibilité plus simple avec des environnements industriels ou robotiques embarqués.

Cela nécessiterait un travail de couplage avec le module YOLO existant.

=== Renforcement du backend SLAM
Une autre amélioration consisterait à compléter les modules backend. Actuellement, seul le *Bundle Adjustment* est implémenté (via g2o). Des fonctionnalités critiques comme :
- *Loop Closure Detection*,
- *Pose Graph Optimization*
restent à intégrer. Elles sont essentielles pour garantir la cohérence globale de la carte sur de longues séquences et limiter les dérives de trajectoire.

== Travaux futurs : enrichissement fonctionnel

=== Visualisation live de la reconstruction
Un ajout majeur serait d'introduire une visualisation en direct de la carte 3D. Cela offrirait :
- un retour immédiat sur la qualité de la reconstruction ;
- la possibilité de naviguer en temps réel sans devoir attendre la fin du processus pour avoir un résultat ;
- une meilleure expérience utilisateur, en particulier pour une utilisation embarquée.

=== Interface utilisateur interactive
L'output du système étant aujourd'hui fragmenté (fichiers .ply, JSON, logs...), une évolution naturelle serait de créer une interface interactive :
- en 3D, via Unity ou une interface web (WebGL, Three.js) ;
- avec exploration de la scène annotée, filtrage par objet, etc.
  Cela rendrait le système plus accessible à des non-spécialistes (opérateurs industriels, chercheurs en robotique, etc.).

=== Amélioration du rendu visuel via Gaussian Splatting
Une piste exploratoire déjà amorcée serait de remplacer le rendu par nuage de points par une visualisation via *Gaussian Splatting*, plus dense, réaliste et expressive. Cela permettrait de :
- mieux percevoir les objets annotés dans la scène ;
- générer des visualisations finales exploitables pour de la documentation ou du pilotage semi-automatisé.

=== Extension vers la recherche d'objet guidée par prompt
Un autre axe d'amélioration serait d'intégrer un modèle comme *YOLO-World* pour permettre à l'utilisateur de chercher un objet donné à partir d'un prompt textuel (ex : "localise l'écran dans la pièce").

