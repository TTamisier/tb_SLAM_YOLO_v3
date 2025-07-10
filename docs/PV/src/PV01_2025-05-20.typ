#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 01 -- Travail de bachelor]
#line(length: 100%)

*Date* : 20 mai 2025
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
  [ Houda Chabbi ], [présent], 
  [ Tom Tamisier ], [présent]
)

== Ordre du jour
1. Accueil
2. Informations générales et directives concernant le travail de Bachelor 
3. Présentation du projet
4. Explications par M. Tamisier de sa compréhension du projet
5. Déroulement du projet et dates importantes
6. Questions et réponses
7. Prochaines séances


== Thèmes abordés et décisions prises

=== 1. Accueil
La séance a débuté par un mot de bienvenue et une présentation des participants. Les objectifs de cette première rencontre ont été brièvement rappelés.

=== 2. Informations générales et directives concernant le travail de Bachelor
- Une première version du cahier des charges doit être faite pour la fin de la semaine 
  - Cette version inclut le contexte et les objectifs
- Le flyer du bachelor est à rendre pour le 11 juin en même temps que le rapport, mais le temps de création n'est pas inclus dans le planning
- Concernant les experts :
  - Il faut prévoir 2 rendez-vous avec les experts
    - Le premier la semaine prochaine
    - Le deuxième avant la fin du projet
  - Faire un mail de présentation, puis les inviter à une séance en présentiel ou sur Teams 
  - Demander aux experts s'ils veulent être en CC de tous les mails
  - Le PV des séances avec les experts est à faire valider par ces derniers

=== 3. Présentation du projet
- Il n'y a pas de contexte précis pour l'utilisation du projet
- Durant le projet, différents prototypes seront réalisés afin de tester différents use cases
- Le projet a été découpé en parties :
  - La première partie est une implémentation de SLAM et YOLO qui permet la détection de tout objet dans une scène 
  - La deuxième partie intègre du prompting pour pouvoir cibler un ou plusieurs objets dans une scène
- En fonction de l'avancement du projet, il pourrait être possible de porter le projet plus loin
- Conceptuellement, les modules YOLO et SLAM sont exécutés en parallèle. Le premier usecase se concentre sur la détection des objets et pas sur le fait de savoir si l'objet est atteignable.
- Pour ce projet, il est envisagé d'utiliser YOLO 8 ou YOLO Word pour prendre en compte le prompt
- Le projet utilisera exclusivement des flux vidéos de caméra monoculaire (ex. caméra de téléphone)

=== 4. Explication de la compréhension du projet par M. Tamisier
- Le projet a pour but de permettre à un robot de naviguer de manière autonome grâce à une reconstruction 3D de l'environnement.
- Le projet repose sur deux modules :
  - SLAM : localisation et cartographie simultanées pour la reconstruction 3D.
  - YOLO : détection d'objets / points d'intérêt qui guideront les décisions de déplacement du robot.
- L'objectif est de tester différentes combinaisons d'implémentations de SLAM et YOLO à travers plusieurs prototypes.
- La démonstration finale idéale devra illustrer de manière simple, mais complète, l'intégration des modules.
- Le projet se basera uniquement sur des vidéos monoculaires.
- Il faudra être attentif aux questions de licence logicielle.

=== 5. Déroulement du projet et dates importantes
- Le cahier des charges doit être terminé pour la semaine prochaine afin d'être prêt pour les entretiens avec les experts 
- L'analyse technologique peut déjà être commencée en parallèle de l'écriture du cahier des charges

=== 6. Questions et réponses
Les questions ont été posées pendant l'échange. Aucune question spécifique n'a été traitée séparément à ce stade.


=== Autres points 
- Dans le cahier des charges, il est important de décrire la démo finale idéale que l'on souhaite atteindre
- Les objectifs du CDC doivent être clairs et concis

== Adéquation au planning
Le planning n'a pas encore été défini

== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Faire une V0 du cahier des charges], [23.05.2025],[haute], [Tom Tamisier],  
  [Prise de contact avec les experts], [20.05.2025],[haute], [Tom Tamisier],  
  [Ajouter les experts sur Gitlab et Teams], [20.05.2025],[haute], [Tom Tamisier],   
  [Commencer l'analyse technologique du projet], [28.05.2025],[haute], [Tom Tamisier],   
)

\
== Date de la prochaine séance 
28.05.2025 10:15 Salle C10.09