#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 07 -- Travail de bachelor]
#line(length: 100%)

*Date* : 02 Juillet 2025
\
*Durée* : 1h
\
*Lieu* : Salle C10.09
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
2. Présentation de l'avancement du système
3. Discussion libre

== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV05)
- le PV est validé

=== 2. Présentation de l'avancement du projet
- Dans l'export des poses il serait intéressant de savoir quel point est la première pose.
- Il est important de savoir quel est le repère monde, c'est-à-dire connaître ses coordonnées
- Il peut être plus pratique de travailler sur une sous-section plus réduite du dataset (10 frames) plutôt que des sous-sections faisant une centaine de frames
- Il peut être intéressant de comparer les poses trouvées avec les poses du dataset pas à pas pour voir quand une déviation survient
- Il faut ajouter davantage de logs pour comprendre et analyser le fonctionnement du système
  - Par exemple, logger toutes les informations des frames, points, etc... à chaque nouvelle entité créée. 
  - On peut également créer un fichier `.ply` à chaque nouveau point pour voir l'évolution
- Pour l'évaluation, ICP est une bonne piste mais il ne prend pas en compte le scale. Il faut donc un moyen de trouver le bon scale
- Les parties manquantes du projet sont :
  1. L'évaluation
  2. Une explication claire de l'implémentation
  3. Une documentation complète du code 
    - ! Attention a bien documenter l'origine du code. Est-ce que le code est réutilisé tel quel, est-ce que l'étudiant l'a modifié ou est-ce qu'il a été retiré ?


=== 4. Discussion libre
- Dans le code, faire attention au nommage des variables afin de ne pas créer de confusion 
  - exemple : `frame_1` est la frame actuelle et `frame_2` est la frame précédente
- Dans le code, ajouter des `TODO` sur les parties qui sont à faire  
- Il faut que l'étudiant puisse expliquer la reconstruction 3D stéréo 
- Une technique de validation possible pour la création de points 3D est de réutiliser la matrice $R t$ pour recréer le point 2D et calculer l'erreur moyenne 
  - Ceci peut être fait pour les points stéréo et les points optimisés

== Adéquation au planning
La progression a pris un peu de retard vis-à-vis du planning défini mais ce retard semble rattrapable pour la fin du projet

== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Avancer la rédaction du rapport], [09.07.2025],[haute], [Tom Tamisier],     
  [Evaluation et validation du code], [09.07.2025],[haute], [Tom Tamisier],     
  [Documenter le code], [09.07.2025],[moyenne], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
*09.07.2025* à *09:45* en  *Salle C10.17*