#import "photo-lab.typ": photo_lab

#let horizontalrule = line(length: 100%, stroke: 0.5pt + luma(200))

#let blockquote(body) = block(
  inset: (left: 1em, top: 0.4em, bottom: 0.4em),
  stroke: (left: 2pt + luma(180)),
  body,
)

#let pandoc-callout(
  body,
  title: "Примечание",
  color-border: luma(160),
  color-bg: luma(245),
) = block(
  width: 100%,
  fill: color-bg,
  stroke: (left: 3pt + color-border),
  inset: 0.8em,
  radius: (right: 3pt),
)[
  #text(weight: "bold")[#title]
  #v(0.2em)
  #body
]

#show: photo_lab.with(
  title: $if(title)$[$title$]$else$"Лабораторная работа"$endif$,
  $if(author)$author: [$author$], $endif$
  $if(date)$date: [$date$], $endif$
)

$body$
