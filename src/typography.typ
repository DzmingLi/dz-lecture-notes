#let body-font = ("Libertinus Serif", "Noto Serif CJK SC")
#let heading-font = ("Libertinus Sans", "Noto Sans CJK SC")

/// Paragraph & body text style
#let body-style(body) = {
  set text(font: body-font, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(
    first-line-indent: 0pt,
    justify: true,
    spacing: 6pt,
    leading: 4.5pt,
  )

  body
}

/// Code block / raw text style
#let code-style(body) = {
  show raw: set block(
    fill: rgb("#f7f7f7"),
    inset: (left: 1em, top: 1em, bottom: 1em),
    above: 1em,
    below: 1em,
    width: 100%,
  )
  show raw.where(block: true): set text(size: 0.8em)
  body
}
