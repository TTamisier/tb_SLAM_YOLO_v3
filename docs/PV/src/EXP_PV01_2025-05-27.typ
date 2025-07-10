#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= RDV Experts 01 -- Travail de bachelor]
#line(length: 100%)

*Date* : 27 mai 2025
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
2. Présentation du contexte
3. Présentation des objectifs
4. Discussion sur les premières pistes envisagées
5. Questions / Réponses

== Thèmes abordés et décisions prises

=== 1. Accueil
La séance a débuté par un mot de bienvenue et une présentation de l'élève. La présence des experts sur Teams et Git a été confirmée. Ils souhaitent être intégrés aux échanges avec les superviseurs.

=== 2. Présentation du contexte
Début de la présentation du cahier des charges provisoire : description du projet, technologies envisagées et principales contraintes. 
- La technologie *Segment Anything* (SAM) de Meta à été évoquée. Bien qu'elle ne soit pas intégrée au projet, il pourrait être pertinent de la mentionner dans le rapport.

=== 3. Présentation des objectifs
- Concernant l'objectif de précision ≤ 10 cm, il a été souligné que cette marge d'erreur doit être interprétée selon l'échelle de l'environnement. Une précision de 10 cm peut être acceptable en intérieur, mais négligeable dans des scènes plus vastes. Il conviendrait de clarifier que le système est destiné à des environnements clos.
- L'utilisation de datasets standardisés pour SLAM YOLO est recommandée pour que mes évaluations soient comparables à d'autres modèles 
- Dans mon environnement (c.f. mes scénarios), il est impératif de connaître les dimensions exactes de l'environnement et des objets qui le composent afin de pouvoir mesurer avec précision la marge d'erreur.

=== 4. Questions / Réponses
- Comment se passe la fusion des données (reconstructions 3D et POS objets), quels outils sont utilisés ? 
  - Un logiciel 3D tel que Blender, qui permet un scripting en Python, permettrait de fusionner les données de reconstruction 3D et de détection. De plus, ce type de rendu convient particulièrement pour la démonstration du système.
- Est-ce qu'il serait possible d'avoir quelque chose de plus granulaire que la bounding box ? 
  - Une piste évoquée serait la classification du pixel volumique (voxel). On regarderait donc à quelle classe appartient le voxel.
- Est-ce que la précision de la bounding box peut s'améliorer au fur et à mesure des itérations du SLAM ? 
	- Il s'agirait d'utiliser les méthodes de détection multi-vues (Multiview) avec YOLO.

- Quels sont les applications industrielles potentielles ?
	- Navigation autonome des robots 
	- Contrôle de qualité 
	- Navigation assistée en voiture
	- Aide à la mobilité pour personnes malvoyantes

=== Autres points 
- Il faut être conscient que le paysage technologique évolue vite. Il est donc important de se fixer avec les technologies d'un instant *T* 
- Apparemment il y a des projets qui permettent de détecter la profondeur sur image fixe. Ceci peut être un élément intéressant à analyser bien que ce ne soit pas dans les objectifs du projet.
- Il peut être intéressant de parler du Gaussian Splatting dans l'analyse
	- Si la technique est facile à ajouter au système et que le temps le permet. Il pourrait être intéressant d'avoir un rendu final qui utilise cette technique.

\
== Date de la prochaine séance 
La date de la prochaine séance n'a pas été fixée, un Doodle sera créé ultérieurement pour fixer la deuxième séance vers la fin du travail de bachelor. 