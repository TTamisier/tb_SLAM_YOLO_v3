#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= RDV Experts 02 -- Travail de bachelor]
#line(length: 100%)

*Date* : 04 Juillet 2025
\
*Durée* : 1h
\
*Lieu* : Salle C10.04
#table(
  columns: (auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Participants*], [*Présence*],
  ), 
  [ Tom Tamisier ], [présent],
  [ Jérôme Page ], [présent],
  [ Robert Van Kommer ], [présent],
)

== Ordre du jour
1. Accueil 
2. Rappel du projet et de ses objectifs
3. Présentation de l'avancement du projet
4. Problèmes et obstacles rencontrés 
5. Questions / Réponses


== Thèmes abordés et décisions prises

=== 2. Rappel du projet et de ses objectifs
La séance a débuté par un rappel du projet et des objectifs fixés. 

=== 3. Présentation de l'avancement du projet
Lors de la présentation sur l'avancement du projet, plusieurs points ont été soulevés par rapport à la présentation en elle-même :
- L'exactitude des schémas est essentielle, notamment pour le nommage des différentes parties (ex. : Le schéma de la pipeline).
- Le terme 'from scratch' suggère un développement entièrement nouveau, ce qui n'est pas le cas ici puisque le projet repose sur une base SLAM existante, bien que rudimentaire
  - Pour qualifier ce SLAM, on peut employer des termes comme "didactiques" ou "glass box" à la place
- La partie "problèmes rencontrés" devrait être formulée différemment dans une présentation. Par exemple en mettant davantage l'accent sur les leçons apprises.

En ce qui concerne le projet, une partie de la discussion a tourné autour de l'évaluation : 
- Au-delà d'une mesure de précision, il est peut-être plus intéressant d'évaluer ce que les deux modules s'apportent mutuellement. En d'autres termes, évaluer la complémentarité des modules SLAM et YOLO
- La compréhension de l'environnement est plus importante que la précision de sa reconstruction

=== 4. Discussion libre / Conseil pour la présentation
- Lors de la présentation, il faut que l'introduction soit soignée. Il faut qu'elle soit : 
  - captivante
  - accessible et explicative
- Une démonstration vidéo de l'application serait un atout majeur lors de la présentation.

\
== Date de la prochaine séance 
Il n'y aura pas de prochaine séance