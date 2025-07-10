#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 03 -- Travail de bachelor]
#line(length: 100%)

*Date* : 4 juin 2025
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
2. Retour de Mme. Chabbi sur le PV de la séance des experts
3. Questions sur les implémentations existantes de SLAM
4. Discussion libre


== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV01)
- L'étudiant peut écrire "étudiant" à la place de "élève" 
- Le PV est validé

=== 2. Retour de Mme. Chabbi sur le PV de la séance des experts
Nous n'avons malheureusement pas eu le temps d'aborder ce sujet 

=== 3. Questions sur les implémentations existantes de SLAM
- Les implémentations de SLAM sont compliquées à mettre en place mais le plus important c'est d'avoir une première implémentation même si elle n'est pas très précise. Une implémentation modulaire veut dire que l'on peut toujours changer ce SLAM plus tard avec un effort minimal. 
- A défaut d'avoir d'autres implémentations fonctionnelles, l'étudiant peut implémenter une version "from scratch" issue d'un site fourni par Mme. Chabbi. 

=== 4. Discussion libre
Concernant l'aspect "mesurable" des objectifs, ces points ont été relevés :
- L'algorithme SLAM s'occupe de remettre en place les invariants euclidiend, mais on ne connaît pas les distances. Il faut donc avoir les mesures incluses dans le dataset. 
- La mesure des 10cm était pensée comme étant la mesure de l'emplacement d'un élément dans son environnement, donc par rapport à d'autres éléments par exemple. Il serait plus pertinent de faire une comparaison entre deux structures 3D, celle que l'on a reconstruite et la ground truth qui lui est associée.

Concernant l'environnement de test / le dataset, ces points ont été relevés :
- Il y a deux choix qui s'offrent à l'étudiant :
  1. Faire le dataset soi-même, modéliser un lieu existant, avoir des mesures précises et un parcours prédéfini. Ceci peut prendre du temps car il faut être rigoureux et précis. 
  2. Utiliser les datasets existants (Kitti, TUM RGB-D, etc.) qui sont un standard pour tester des implémentations SLAM
- Quel que soit le choix, il est important d'arriver avec une proposition 
- Il peut également être bénéfique d'avoir fait une démarche de création du dataset pour montrer la réflexion qui est derrière
- Il est important que ce choix soit vite défini 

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
  [Prendre une décision sur le dataset à utiliser], [10.06.2025],[haute], [Tom Tamisier],     
  [Changer la salle pour les séances hebdomadaires de c10.09 à c10.17], [10.06.2025],[moyenne], [Tom Tamisier],     
  [Implémenter le version de SLAM from scratch], [10.06.2025],[haute], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
10.06.2025 10:15 Salle C10.17