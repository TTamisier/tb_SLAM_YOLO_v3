#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 04 -- Travail de bachelor]
#line(length: 100%)

*Date* : 10 juin 2025
\
*Durée* : 1h
\
*Lieu* : Salle C10.17
#table(
  columns: (auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Participants*], [*Présence*],
  ), 
  [ Nicolas Schroeter ], [présent], 
  [ Houda Chabbi ], [présente], 
  [ Tom Tamisier ], [présent]
)

== Ordre du jour
1. Validation du PV précédent
2. Prise de décision sur le dataset à utiliser
3. Présentation de la version SLAM qui va être utilisée
4. Présentation de la version version YOLO qui va être utilisée
5. Discussion libre

== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV03)
- Le PV est validé

=== 2. Prise de décision sur le dataset à utiliser
Le dataset TUM RGB-D ne contient *pas de ground truth pour l'environnement 3D*, mais uniquement la *trajectoire de la caméra* (sous forme de poses).
- Peut-on utiliser la trajectoire de la caméra comme référence même si aucune carte 3D de l'environnement n'est fournie (absence de données de profondeur) ?
	- *Reconstruction implicite* : En utilisant les poses (tx, ty, tz, qx, qy, qz, qw), on peut reconstituer une estimation des positions relatives.
	- *Liaison 2D ↔ 3D* :
	    - Associer un point 3D reconstruit (par SLAM) à sa position dans la ground truth (trajectoire).
	    - Utiliser la *frame 2D commune* pour faire ce lien.
	    - Appliquer l'algorithme *ICP (Iterative Closest Point)* pour aligner la reconstruction estimée avec les trajectoires de référence.
- Le dataset fournit les poses sous la forme :  `timestamp tx ty tz qx qy qz qw`
	- Le vecteur *T = (tx, ty, tz)* correspond à la *translation*.
	- Le quaternion *(qx, qy, qz, qw)* encode la *rotation*, convertible en matrice *R*.
	- La *matrice intrinsèque K* (paramètres de la caméra) est fournie dans le dataset.
	- Avec R, T et K, on peut construire la *matrice de projection P (3x4)* :  
	    `P = K * [R | T]`

Avant toute exploitation du dataset, il est impératif de *valider son adéquation* avec les objectifs du projet. Cela inclut :
- *Conceptualisation de l'usage* :
    - Que contient exactement le dataset ?
    - Que souhaite-t-on en tirer ?
- *Validation par étapes* :
    - Documenter et valider chaque étape de traitement ou d'exploitation.
    - Justifier l'utilisation de chaque composant du dataset

=== 3. Présentation de la version SLAM qui va être utilisée
La version de SLAM qui va être utilisée est l'implémentation "from scratch" du repo : *github.com/spmallick/learnopencv*. L'implémentation dans le système doit être modulaire pour permettre de passer à une autre version dans le futur.



== Adéquation au planning
Le planning actuel n'est plus valable, un nouveau planning va être établi dans lequel les objectifs secondaires seront enlevés.
== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Refaire le planning], [18.06.2025],[haute], [Tom Tamisier],     
  [Conceptualiser le système], [18.06.2025],[haute], [Tom Tamisier],     
  [Analyser le dataset et/ou trouver un dataset plus adapté], [18.06.2025],[haute], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
*18.06.2025* à *09:45* en  *Salle C10.17*