// Example flyer for HEIA-FR Bachelor thesis summary
// Jacques Supcik, July 2025

#import "lib/flyer.typ": flyer, summary
#import "lib/profs.typ": SCR, CHB
#set text(lang: "fr")

#let student = (
  first_name: "Tom",
  last_name: "Tamisier",
  gender: "M",
)

#let expert_1 = (
  first_name: "Jérôme",
  last_name: "Page",
  gender: "M",
)

#let expert_2 = (
  first_name: "Robert",
  last_name: "Van Kommer",
  gender: "M",
)

#show: flyer.with(
  program: "ISC",
  year: 2025,
  students: (student,),
  professors: (SCR, CHB),
  client: [Institut iCoSys, Institut iSIS],
  int_contact: [Institut iSIS],
  acronym: [-],
  number: [B25ISC29],
  theme: [Computer Vision],
  experts: (expert_1, expert_2),
  sdg_goals: (),
  title: [SLAM et YOLO pour de la navigation autonome],
)

#columns(2, [

  #summary([
    #include "summary.typ"
  ])

  == Contexte
  #include "context.typ"

  == État initial du projet
  #include "etat_initial.typ"

  == Objectifs
  #include "objectifs.typ"

  == Travail effectué
  #include "travail_effectue.typ"

  == Résultats
  #include "résultats.typ"

  == Améliorations
  #include "ameliorations.typ"


])
