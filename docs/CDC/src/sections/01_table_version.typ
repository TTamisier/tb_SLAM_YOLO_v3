#import "../versions.typ": *

= Tableau de versions
#table(
    columns: (auto, auto, 1fr,),
    inset: 7pt,
    stroke: none,
    align: left,
   // table.hline(start: 0),
    // Titre du tableau
    table.header(
        [*Version*],
        [*Date*],
        [*Modifications*],
    ),
    table.hline(),
    // 
    ..for (version, date, changes) in versions {
    (version, date.display(), changes)
  }
)