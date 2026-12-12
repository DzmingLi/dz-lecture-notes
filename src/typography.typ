#import "constants.typ": FONTS, INDENT, LEADING

/// Paragraph & body text style
#let body-style(body) = context {
  let chinese = text.lang == "zh"
  let body-leading = 2.6pt
  set text(font: FONTS.body, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(
    first-line-indent: (amount: if chinese { 2em } else { INDENT }, all: chinese),
    justify: true,
    spacing: body-leading,
    leading: body-leading,
  )

  // Lists
  set terms(hanging-indent: INDENT)
  set enum(indent: INDENT / 2, numbering: "1.")
  set list(indent: INDENT)

  // Loose lists get extra space above and below.
  let non-tight-style = it => {
    set par(spacing: LEADING * 2)
    v(LEADING * 2, weak: true)
    it
    v(LEADING * 2, weak: true)
  }

  show enum.where(tight: false): non-tight-style
  show list.where(tight: false): non-tight-style
  show terms.where(tight: false): non-tight-style

  let list-block(it) = {
    // no nested indents
    set terms(indent: 0em)
    set enum(indent: 0em)
    set list(indent: 0em)

    set block(breakable: true)
    v(weak: true, LEADING)
    it
    v(weak: true, LEADING)
  }

  show list: list-block
  show enum: list-block
  show terms: list-block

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
  set raw(theme: "grayscale.tmTheme")
  body
}

/// Hyperlink and internal reference style
#let link-style(body) = {
  show link: it => {
    if type(it.dest) != str {
      // local link
      it
    } else if (it.body == [#it.dest]) {
      // URL (no custom text)
      set text(fill: blue)
      set text(font: "DejaVu Sans Mono", size: 0.8em)
      box(it)
    } else {
      // URL (custom text)
      set text(fill: blue)
      show text: underline
      box(it)
    }
  }

  body
}
