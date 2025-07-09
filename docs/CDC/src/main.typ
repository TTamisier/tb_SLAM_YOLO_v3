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
  paper_type: "Cahier des charges",
  author: "Tom Tamisier"
)

#include "sections/0_title.typ" 
#pagebreak()

#include "sections/01_table_version.typ"
#pagebreak()

#include "sections/1_table_des_matieres.typ" 
#pagebreak()

#include "sections/2_context.typ" 
#pagebreak()

#include "sections/3_contraintes.typ" 

#include "sections/4_objectifs.typ" 
// #include "sections/4-1_objectif_durabilite.typ"
#pagebreak()

#include "sections/5_activiter_taches.typ" 
#include "sections/6_planning.typ" 
#pagebreak()

#include "sections/7_table_reference.typ" 
#include "sections/8_table_illustration.typ"