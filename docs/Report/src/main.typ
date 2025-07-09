// -------------------------------------------------------------------
// Copyright © 2024 Tom Tamisier
// License MIT
// -------------------------------------------------------------------
// Author : Tom Tamisier <tom.tamisier@hes-so.ch>
// Date   : 21. May 2025

// -------------------------------------------------------------------
//  Specifications for Bachelor's Thesis (HEIA)

// -------------------------------------------------------------------

#import "parameters.typ": *

#show: my_template.with(
  title: "Travail de Bachelor : SLAM et YOLO pour de la navigation autonome",
  paper_type: "Rapport",
  author: "Tom Tamisier"
)

#include "sections/title.typ" 
#pagebreak()

#include "sections/version_table.typ"
#include "sections/info_contact.typ" 
#pagebreak()

#include "sections/table_des_matieres.typ" 
#pagebreak()

#include "sections/01_introduction/executive_summary.typ"
#pagebreak()

/* ----------- intro -----------*/
#include "sections/01_introduction/context.typ" 
#include "sections/01_introduction/objectifs.typ"
#include "sections/01_introduction/structure.typ"

/* --------- analyse -------------*/
= Analyse
#include "sections/02_analyse/analyse_SLAM.typ"
#include "sections/02_analyse/analyse_YOLO.typ"
#include "sections/02_analyse/choix_slam_yolo.typ"
#include "sections/02_analyse/analyse_couplage.typ"
#include "sections/02_analyse/dataset.typ"


/* --------- conceptualisation -------------*/
= Conceptualisation
#include "sections/03_conceptualisation/concept_system.typ"
#include "sections/03_conceptualisation/conception_donnee.typ"

/* --------- Implémentation -------------*/
= Implémentation
#include "sections/04_implementation/prerequis.typ"
#include "sections/04_implementation/implementation_SLAM.typ"
#include "sections/04_implementation/implementation_YOLO.typ"
#include "sections/04_implementation/couplage_technologies.typ"

/* --------- test et validation -------------*/
= Test et validation
#include "sections/05_test-et-validation/validation_systeme.typ"
#include "sections/05_test-et-validation/evaluation_systeme.typ"

/* --------- problèmes rencontrés -------------*/
#include "sections/06_outro/problemes_rencontres.typ"

/* --------- evolution futures -------------*/
#include "sections/06_outro/evolutions_futures.typ"


/* --------- outro -------------*/
#include "sections/06_outro/conclusion.typ"
#include "sections/06_outro/declaration_honneur.typ"
#include "sections/06_outro/utilisation_IA.typ"
#include "sections/06_outro/7_table_reference.typ"
#include "sections/06_outro/8_table_illustration.typ"
#include "sections/06_outro/glossaire.typ"