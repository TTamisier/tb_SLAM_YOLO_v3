#set text(font: "barlow")
#set page(header: [
    #set text(9pt)
    #smallcaps[Travail de bachelor - 2025]
    #h(1fr) Tom Tamisier
  ],)
#align(center)[= PV 05 -- Travail de bachelor]
#line(length: 100%)

*Date* : 18 juin 2025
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
2. Validation du nouveau planning
3. Présentation du nouveau dataset trouvé
4. Retours sur le rapport
5. État des lieux de l'avancement
6. Discussion libre

== Thèmes abordés et décisions prises

=== 1. Validation du PV précédent (PV04)
- Attention, l'utilisation du ICP n'est pas un impératif mais une piste à suivre
- sinon le PV est validé

=== 2. Validation du nouveau planning
Le nouveau planning a été validé

=== 3. Présentation du nouveau dataset trouvé
- Ce nouveau dataset peut être utilisé pour l'évaluation et la validation du SLAM car il possède une ground truth de l'environnement
- L'autre dataset (TUM-RGB-D) sera donc utilisé pour l'évaluation du module YOLO

=== 4. Retours sur le rapport
Dans la section "modélisation des données", le schéma réalisé reflète trop l'implémentation des classes et non le lien entre les données. 
- Il faut réaliser un schéma EA pour comprendre et modéliser la manière dont les données sont liées entre elles. Pour savoir, par exemple, comment remonter d'un point 3D à une frame. 
- Les attributs du schéma de classe doivent avoir des noms plus descriptifs. Par exemple, renommer `pt` en `point3D`

En ce qui concerne l'implémentation du SLAM, il serait intéressant de le réécrire soi-même afin d'être sûr de n'avoir que les parties qui nous intéressent. Ce processus doit être documenté afin que l'on comprenne ce qui a été retiré, modifié ou ajouté. 

== Adéquation au planning
Un nouveau planning a été réalisé. Le retard mentionné dans les PV précédents n'est donc plus d'actualité avec le nouveau planning

== Tâches à réaliser
#table(
  columns: (auto, auto, auto, auto),
  inset: 5pt,
  align: horizon,
  table.header(
    [*Description*], [*Date*], [*Priorité*], [*Assignation*]
  ), 
  [Faire un schéma EA pour les données], [25.06.2025],[haute], [Tom Tamisier],     
  [Refactor du code], [25.06.2025],[haute], [Tom Tamisier],     
  [Avancer les algorithme backend], [25.06.2025],[haute], [Tom Tamisier],     
)

\
== Date de la prochaine séance 
*25.06.2025* à *09:45* en  *Salle C10.17*