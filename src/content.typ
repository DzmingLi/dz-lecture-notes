#import "constants.typ": FONTS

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
