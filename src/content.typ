/// Math element style
#let math-style(body) = {
  show math.equation: it => {
    set text(font: "New Computer Modern Math")
    it
  }

  show math.equation.where(block: true): it => {
    set block(breakable: true, above: 11pt, below: 11pt)
    it
  }

  body
}
