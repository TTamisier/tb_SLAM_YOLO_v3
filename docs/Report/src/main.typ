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
#include "sections/02_analyse/analyse_SLAM.typ"


/* --------- conceptualisation -------------*/



/* --------- test et validation -------------*/



/* --------- evolution futures -------------*/



/* --------- outro -------------*/
#include "sections/06_outro/conclusion.typ"
#include "sections/06_outro/declaration_honneur.typ"
#include "sections/06_outro/7_table_reference.typ"
#include "sections/06_outro/8_table_illustration.typ"
#include "sections/06_outro/glossaire.typ"