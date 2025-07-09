== Choix de l'algorithme SLAM et YOLO
Dans cet section, nous prenons une décisions sur quels implémentations de SLAM et de YOLO nous utilisons pour le projet.

=== Choix de SLAM
L'implémentation qui a été choisie est `pySLAM` . Ce choix c'est porté sur le langage utilisé et la simplicité du projet. Bien que cette implémentation est peut-être moins complète que les autres, elle reste adaptée à une approche d'expérimentation et d'analyse. Il sera plus facile de comprendre son fonctionnement et de pouvoir ensuite l'implémenter dans un système avec YOLO

=== Choix de la version YOLO
La version de YOLO qui à été sélectionnée est YOLOv11. Cette version a été choisie pour sa faible latence et sa capacité a pouvoir être utilisée avec un CPU. Ce qui pourrait être primordial sur un prototype embarqué.