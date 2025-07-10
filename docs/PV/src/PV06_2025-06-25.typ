#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 06 -- Travail de bachelor]
#line(length: 100%)

*Date* : 25 juin 2025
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
2. Validation de la structure de données
3. Discussion sur les résultats obtenus
4. Discussion libre

== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV05)
- le PV est validé

=== 2. Validation de la structure de données
- Il faut différencier les points 3D stéréo (ceux issus de la triangulation) et points 3D finaux (post bundle adjustment) 
	- Ceci permet de garder la "map" de base (point stéréo) et de la comparer à la map finale (points post-BA) 
	- On peut ensuite faire une évaluation de type RMSE sur ces deux nuages de points
- En plus d'un schéma EA pour les données, on peut également faire un schéma montrant l'évolution des données (point 2D -> triangulation -> BA)
- Synthèse de changement à effectuer : 
	- Pour l'entité "FRAME", il faut enlever les keypoints et les descriptors 
	- Ajouter une deuxième point 3D pour les points post bundle adjustment
	- Ajouter un lien entre la bounding box et le point 2D
- Actuellement nous utilisons ORB pour la détection de points, mais cette technologie est adaptée à la détection de features. Mais est-elle adaptée à la détection d'objets ? 

=== 4. Discussion libre
- Comment trouver l'emplacement d'un objet ?
	- Pour l'instant nous avons juste des points qui sont annotés mais nous voulons savoir où se trouve l'objet auquel appartient ce point. En théorie, on veut pouvoir mettre une bounding box dessus 
	- Une idée qui a été discutée est d'augmenter la densité de points détectés dans les bounding boxes afin de pouvoir faire davantage de matching de points
	- Il existe également des modèles permettant de recréer un objet en 3D grâce à un grand nombre de points. 
- Pour ce qui est de l'évaluation du système, si le temps vient à manquer, il est impératif que la méthodologie soit expliquée 
- Nous arrivons bientôt au bout du temps imparti, il est important de bien prioriser les prochaines tâches
- Pour mieux comprendre le fonctionnement du système :
	- Il faut mieux comprendre ce qu'est le repère monde
	- Essayer de tracker un point de bout à bout
- Un élément manquant et qui semble empiéter sur le bundle adjustment est le tracking de points qui n'est actuellement pas implémenté
- Il serait intéressant de préciser les repères dans lesquels sont exprimés les points.

== Adéquation au planning
La progression semble prendre un peu de retard vis-à-vis du planning défini

== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Faire une démo], [02.07.2025],[haute], [Tom Tamisier],     
  [Continuer l'implémentation], [02.07.2025],[haute], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
*02.07.2025* à *09:45* en  *Salle C10.17*