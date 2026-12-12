#import "constants.typ": FONTS, LEADING

/// Math element style
#let math-style(body) = {
  show math.equation: it => {
    set text(font: FONTS.math)
    it
  }

  show math.equation.where(block: true): it => {
    set block(breakable: true, above: 11pt, below: 11pt)
    it
  }

  body
}

/// Figures style
#let figure-style(body) = {
  show figure: it => {
    v(LEADING * 2)
    it
    v(LEADING * 2)
  }

  show figure.caption: it => context {
    set text(size: 0.9em)
    smallcaps[#it.supplement #it.counter.display()#it.separator]
    it.body
  }

  show figure.where(kind: table): it => {
    set table.hline(stroke: 0.5pt)
    set table(
      align: left,
      stroke: (_, y) => (
        top: if y <= 1 { 1pt } else { 0pt },
        bottom: 1pt,
      ),
    )
    show table.cell.where(y: 0): it => {
      show text: emph
      it
    }
    set figure.caption(position: top)
    set figure(gap: 1em)
    it
  }

  body
}

// Keep top-level figures together with the paragraph flow. Apply this before
// other show rules wrap the document body in styled elements.
#let figure-flow(body) = {
  if not body.has("children") {
    return body
  }

  for item in body.children {
    if item.func() == figure {
      v(LEADING / 4, weak: true)
      box(width: 100%, item)
      linebreak()
    } else {
      item
    }
  }
}
