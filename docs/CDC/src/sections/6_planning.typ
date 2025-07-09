#import "@preview/timeliney:0.2.0"
#import "../parameters.typ": *
#set page(flipped: true, margin: (top:3em, left: 5em, bottom: 3em))
#set text(size: 10pt)


= Planning
#timeliney.timeline(
  spacing: 3.5pt,
  grid-style: (
    stroke: (
      dash: "dotted",
      thickness: 0.4pt,
    ),
  ),
  show-grid: true,
  milestone-overhang: 5pt,
  milestone-layout: "in-place",
  box-milestones: true,
  {
    import timeliney: *
    
      
    headerline(group(([*2025*], 8)))
    headerline(
      group(..range(8).map(n => strong("P" + str(n + 13)))),
    )

    taskgroup(title: [*Préparation du projet*], {
      task("Kickoff meeting", (0.2, 0.3), style: task-style)
      task("Mise en place des canaux de communication", (0.2, 0.5), style: task-style)
      task("Création du cahier des charges", (0.2, 1), style: task-style)
      
    })

    taskgroup(title: [*Objectif Principal*], {
      task("Analyse SLAM et YOLO", (1, 1.3), style: task-style)
      task("Analyse du couplage de SLAM et YOLO", (1.3, 2), style: task-style)
      task("Choix de l'algorithme YOLO et SLAM", (1.95, 2.05), style: balise-style)
      task("Définition et création du scénario de test", (1.8, 2.3), style: task-style)
      task("Conceptualisation du système", (2.3, 2.75), style: task-style)
      task("Implémentation et évaluation de SLAM", (2.75, 3.75), style: task-style)
      task("Implémentation et évaluation de YOLO", (3.75, 4.3), style: task-style)
      task("Évaluation du prototype complet", (4.3, 4.8), style: task-style)
      task("Livrable 1", (4.75,4.85), style: balise-style)
    })

    taskgroup(title: [*Objectif secondaire 1*], {
      task("Analyse de YOLO-World", (4.8, 5), style: task-style)
      task("Implémentation du protoype 2", (5, 6), style: task-style)
      task("Évaluation du protoype 2", (6, 6.5), style: task-style)
      task("Livrable 2", (6.45, 6.55), style: balise-style)
    })

    taskgroup(title: [*Objectif secondaire 2*], {
      task("Analyse du Gaussian Splatting", (6.5, 6.8), style: task-style)
      task("Implémentation du Gaussian Splatting", (6.7, 7.3), style: task-style)
      task("Livrable 3", (7.25, 7.35), style: balise-style)
    })

  taskgroup(title: [*Validation et Documentation*],{
      //   (
      //     (
      //       type: "task",
      //       name: "Test et validation",
      //       lines: (
      //         (from: 3, to: 4, style: task-style),
      //         (from: 6, to: 7, style: task-style),
      //       ),
      //   ),
      // )
      (
          (
            type: "task",
            name: "Documentation du code",
            lines: (
              (from: 3.3, to: 4.3, style: task-style),
              (from: 5.3, to: 6.5, style: task-style),
            ),
        ),
      )
      task("Rédaction du rapport", (1, 8), style: task-style)
      task("Préparation du rendu du code", (7, 8), style: task-style)
      task("Rendu du rapport et du flyer", (7.9, 8), style: balise-style)
    })

    milestone(
      at: 9,
      style: none,
      align(center, [
        *Rendu du rapport*\
        11 juillet 2025
      ])
    )

  }
)


//#grid(
//  columns: (auto, auto),
//  gutter: 5pt,
//  align: horizon,
//  line(length: 2cm,stroke: 7pt + gray),
//  text("Temps prévu"),
//  line(length: 2cm,stroke: 7pt + color_red),
//  text("Temps de retard"),
  //line(length: 2cm,stroke: 7pt + secondary-color),
//  text("Temps de correction"),
//)
