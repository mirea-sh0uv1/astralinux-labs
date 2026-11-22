#let photo_lab(
  title: "Лабораторная работа",
  author: none,
  date: none,
  body,
) = {
  set document(title: title)

  set page(
    paper: "a4",
    margin: (top: 15mm, bottom: 15mm, left: 15mm, right: 15mm),
    numbering: "1 / 1",
  )

  set text(
    font: ("DejaVu Sans", "Liberation Sans", "Noto Sans"),
    size: 10.5pt,
    lang: "ru",
  )

  set par(
    leading: 0.55em,
    spacing: 0.8em,
  )

  show heading.where(level: 1): it => {
    v(0.8em)
    text(size: 12pt, weight: "bold", it)
    v(0.3em)
  }

  show figure.where(kind: image): it => {
    set image(width: 100%)
    v(0.4em)
    block(width: 100%)[
      #align(center)[
        #block(
          stroke: 0.5pt + luma(210),
          radius: 3pt,
          clip: true,
          width: 100%,
          it.body,
        )
        #if it.caption != none [
          #v(0.25em)
          #set text(size: 9pt, fill: luma(80))
          #it.caption.body
        ]
      ]
    ]
    v(0.5em)
  }

  block(width: 100%)[
    #text(size: 16pt, weight: "bold", title)
    #if author != none or date != none [
      #h(1fr)
      #set text(size: 9pt, fill: luma(100))
      #if author != none [#author]
      #if author != none and date != none [ · ]
      #if date != none [#date]
    ]
    #v(0.2em)
    #line(length: 100%, stroke: 0.75pt + luma(180))
  ]

  v(0.6em)
  body
}
