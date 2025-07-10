#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 02 -- Travail de bachelor]
#line(length: 100%)

*Date* : 28 mai 2025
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
  [ Houda Chabbi ], [excusée], 
  [ Tom Tamisier ], [présent]
)

== Ordre du jour
1. Validation du PV précédent
2. Retours sur le cahier des charges
3. Retours sur la séance avec les experts
4. Discussion libre
5. Valider l'horaire des prochaines séances
6. Accès aux GPU de l'école


== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV01)
Le PV a été validé

=== 2. Retours sur le cahier des charges
- On ne sait pas le temps que prend le temps de SLAM, donc on va mettre les autres objectifs en secondaires, cette décision a été prise par les superviseurs.
- Pour l'instant on oublie l'utilisation des datasets standardisés, c'est une étape qui peut être implémentée à la fin du projet si le temps à disposition est suffisant.
- L'objectif secondaire de Gaussian Splatting a été ajouté pour que l'élève puisse explorer cette technologie si le temps le permet.
- Enlever les activités de l'objectif 2
- Enlever toute mention des 3 scénarios 
- L'implémentation se fait par module, un module SLAM et un module YOLO. Ensuite les deux modules sont mis dans la même pipeline pour créer le prototype du système

=== 3. Retours sur la séance avec les experts
-  Les experts ont dit de faire attention à l'erreur de 10cm car cela dépend de la taille de l'environnement. Nous allons donc préciser que l'environnement que nous allons utiliser est intérieur. 
- Les experts ont mentionné le fait qu'il pourrait être intéressant d'utiliser les datasets standardisés pour tester notre système.
  - Ce qui nous intéresse n'est pas la comparaison à d'autres modèles parce qu'on ne veut pas faire le meilleur système. Néanmoins, les datasets standardisés peuvent être analysés en fin de projet avant les objectifs secondaires.
- Il serait intéressant d'évoquer les applications industrielles dans la partie contexte du CDC

- Le PV semble être clair, les échanges sont compréhensibles.

=== 4. Discussion libre
- Il faut analyser le fonctionnement global de SLAM et ensuite comprendre les interfaces que je pourrais utiliser pour le connecter avec YOLO
- Les choix des versions se font par rapport aux besoins des objectifs évoqués
- Paralléliser les tâches "définition du scénario" et "choix des versions SLAM et YOLO"

=== 5. Valider l'horaire des prochaines séances
Les disponibilités de M. Schroeter sont : 
- Semaine prochaine : mercredi à partir de 9h45
- Les semaines qui suivent : mercredi dès 9h

=== 6. Avoir accès au GPU de l'école
- Il peut être intéressant d'avoir accès au cluster de GPU de l'école 
  - Il faut se renseigner en C10.08 pour savoir comment y accéder et l'utiliser 

== Décisions prises
- Mettre l'implémentation du SLAM et du YOLO en objectif principal et le reste en objectifs secondaires
- Dans le cahier des charges :
  - Enlever les activités / tâches des objectifs secondaires
  - N'avoir qu'un seul scénario de test et pas trois 
  - Préciser dans les objectifs que le scénario de test qui va être créé est en intérieur pour justifier les 10cm de marge d'erreur

== Adéquation au planning
Il y a un léger retard sur le planning, environ 1 à 2 jours

== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Finir l'analyse de YOLO et SLAM], [04.06.2025],[haute], [Tom Tamisier],     
  [Faire un choix de version pour SLAM et YOLO], [04.06.2025],[haute], [Tom Tamisier],     
  [Analyser le couplage de SLAM et YOLO], [04.06.2025],[moyenne], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
04.06.2025 09:45 Salle C10.09