#let body-font = "PT Sans"
#let title-font = "Barlow"

// Set colors
#let primary-color = rgb("0f0ade") // alpha = 100%
#let alpha = 60%
// change alpha of primary color
#let secondary-color = color.mix(color.rgb(100%, 100%, 100%, alpha), primary-color, space:rgb)
#let color-words= ()
#let color_red = rgb("#f64747")
#let color_orange = rgb("#fabe58")
#let color-balise = rgb("f9b42d")

/* planning */
#let task-title-style = (stroke: 3pt + secondary-color)
#let task-style = (stroke: 3pt + gray)
#let task-style-late = (stroke: 3pt + color_red)
#let task-style-corrections = (stroke: 3pt + secondary-color)
#let balise-style = (stroke: 10pt + color-balise)
#let milestone-style_1 = (stroke: (dash: "dashed", thickness: 1.5pt, paint: color-balise))
#let milestone-style_2 = (stroke: (dash: "dashed", thickness: 1.5pt, paint: color-balise))

#let current_week = (
  stroke: (
    thickness: 28pt, 
    paint: rgb(249, 180, 45,50)
  )
)

// TEMPLATE CODE

#let my_template(
  title: [Paper title],
  paper_type: [Paper type],
  author: [],
  body
) = {
  import "@preview/codly:1.2.0": *
  show: codly-init.with()
  
  codly(
    stroke: 1pt + luma(150),
    radius: 0.6em,
    zebra-fill: luma(245),
    lang-inset: 0.5em,
    lang-outset: (x: 0.5em, y: 0em),
    breakable: true,
    highlights: (
    ),
    languages: (
      python: (name: " Python", icon: "🐍", color: rgb("#89c4f4")),
      shell : (name: "")
      
    )
  )
  set page(
    margin: 1in,
    numbering: "1",
    number-align: right,
  )
  
  set text(
    font: body-font, 
    lang: "fr",
    size: 12pt,
    hyphenate: false
  )
  
  set par(
    justify: true, 
    linebreaks: "optimized",
    spacing: 1.5em,
  )
  
  set list(
      marker: ([•], [◦]),
      indent: 0.5in - 1.75em,
      body-indent: 1.3em,
  )
  
  set heading(numbering: (..nums) => {
    let level = nums.pos().len()
    // only level 1 and 2 are numbered
    let pattern = if level == 1 {
      "1."
    } else if level == 2 {
      "1.1."
    } else if level == 3 {
      "1.1"
    }
    if pattern != none {
      numbering(pattern, ..nums)
    }
  })
  
  
  
  //ordered list colored
  set enum(
    indent: 0.5in - 1.5em, 
    numbering: n => [#text(fill: primary-color, numbering("1.", n))],
    body-indent: 0.75em,
  )
  
  //unordered list colored
  set list(
    indent: 0.5in - 1.75em,
    body-indent: 1.3em, 
    marker: n => [#text(fill: primary-color,"•")]
  )
  
  show heading: set text(font: title-font, fill: primary-color)
  show heading.where(level: 4): it => text(it, fill: black)
  show heading.where(level: 4): set heading(numbering: none)

  show regex(if color-words.len() == 0 { "$ " } else { color-words.join("|") }): text.with(fill: primary-color)
  show outline.entry: it => text(size: 12pt, weight: "regular",it)

  set raw(
    tab-size: 4,
    block: true,
  )

  show raw: set text(
    font: "Cascadia Code",
    size: 10pt,
  )

show raw.where(block: false) : it => h(0.3em) + box(fill: primary-color.lighten(90%), outset: 0.2em, it) + h(0.3em)

  // show raw.where(block: true): block.with(
  //   fill: luma(250),
  //   inset: (x: 10pt, y: 8pt),
  //   width: auto,
  //   breakable: true,
  //   outset: (y: 7pt),
  //   radius: (left: 0pt, right: 6pt),
  // )

  // show raw.where(block: true): set par(leading: 1em)

  // TITLE PAGE
  [

  #import "versions.typ": *

  #grid(
    columns: (2fr, 1fr, 1fr),
    gutter: 1em,
     align(left)[
      #image("./img/logos/logo_heia-fr.png", width: 100%)
    ],
    align(right)[
      #image("./img/logos/icosys-logo.png")
  
    ],
    align(right)[
      #image("./img/logos/logo_isis.png", width: 60%)
    ]
  )
  #align(horizon + center)[
    #text(size: 12pt, [Filière Informatique et systèmes de communication])
    
    #text([Orientation ingénierie des données])
    #v(0.5em)
    #text(font: title-font, fill: rgb("0f0ade"), size: 29pt, weight: "bold", 
    title
    )
    #v(0.5em)
    #text(size: 18pt, paper_type)
    
    #line(length: 100%)
    
    #text(size:1.3em, author)
    
    20.05.2025 - 11.07.2025
  
    \
    \
    \
    Superviseur.e.s : Nicolas Schroeter, Houda Chabbi
    
    Experts : Jérôme Page, Robert van Kommer
  
  ]
  
  #align(bottom+center)[
    version: #versions.last().version - #versions.last().date.display()
  ]
  ]
  body
}