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

/// A local table of contents for the sections between two chapter headings.
#let chapter-contents(chapter, chapters, sections) = context {
  let start = chapter.location()
  let next = query(chapters.after(start, inclusive: false)).first(default: none)
  let sections = sections.after(start)
  if next != none {
    sections = sections.before(next.location())
  }
  if query(sections).len() == 0 {
    return
  }

  set align(left)
  set text(font: body-font, size: 10pt, weight: "regular")
  set par(first-line-indent: 0pt, justify: false)
  v(1em, weak: true)
  outline(title: none, target: sections, indent: 0pt)
}

/// Section heading style
#let heading-style(chapters, sections, chapter-outline, body) = {
  // Match the hierarchy of 11 pt lecture notes, with upright numbering.
  let heading-func = (size, above, below, it) => {
    set text(size: size)
    set par(first-line-indent: 0pt, justify: false)
    block(
      sticky: true,
      above: above,
      below: below,
      {
        if it.numbering != none and it.outlined {context {
          counter(heading).display(it.numbering)
          h(1em)
        }}
        it.body
        if it.level == 2 {
          show: box.with(width: 1fr)
          show: align.with(right)
          line(
            length: 100% - 0.8em,
            start: (0%, -0.225em),
            stroke: (paint: black, cap: "round", thickness: 0.75pt),
          )
        }
      },
    )
  }

  show heading.where(level: 1): set heading(supplement: "Chapter")
  // Chapter
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set align(center)
    set par(first-line-indent: 0.0em, justify: false)
    set text(hyphenate: false)
    block(
      width: 100%,
      height: auto,
      {
        set text(size: 17.28pt)
        emph(it.body)
      }
        + if it.outlined {
          emph[
            #v(0.9em, weak: true)
            #if it.numbering != none and it.outlined {context [
              #set text(size: 12pt)
              #smallcaps[Chapter] #counter(heading).display(it.numbering)
            ]}
          ]
        },
    )
    if chapter-outline {
      chapter-contents(it, chapters, sections)
    }
    v(2em + 4pt, weak: true)
  }

  // Section
  show heading.where(level: 2): it => heading-func(14.4pt, 18pt, 12pt, it)

  // Sub-section
  show heading.where(level: 3): it => heading-func(12pt, 17pt, 8pt, it)

  // Styles for all headings
  show heading: it => {
    // Chapter openings retain the stock text metrics rather than the body grid.
    set text(top-edge: "cap-height", bottom-edge: "baseline") if it.level == 1
    set text(
      font: heading-font,
      hyphenate: false,
      weight: "regular",
    )
    if it.level >= 4 { heading-func(11pt, 17pt, 8pt, it) } else { it }
  }
  set heading(numbering: "1.1")

  body
}

/// Apply the print template. In a bundle, pass the print document's label as heading-scope.
#let style(body, chapter-outline: false, heading-scope: none) = {
  let chapters = selector(heading.where(level: 1))
  let sections = selector(heading.where(level: 2, outlined: true))
  if heading-scope != none {
    chapters = chapters.within(heading-scope)
    sections = sections.within(heading-scope)
  }

  show: body-style
  show: heading-style.with(chapters, sections, chapter-outline)
  show: code-style
  show: math-style
  set page(margin: (bottom: 7%), header: none, numbering: "1")

  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    it
  }

  body
}

#let _fit(min: 2em, max: 4em, max-ratio: 100%, body) = layout(size => {
  let fits(it) = {
    let measured-size = measure(width: size.width, it)
    measured-size.height < size.height and measured-size.width < size.width * max-ratio
  }
  let measured-size = measure(width: size.width, body)

  let size = max
  let INCREMENT = 0.1em

  while not fits({
    set text(size: size)
    body
  }) {
    if size - INCREMENT < min {
      break
    }
    size -= INCREMENT
  }

  {
    set text(size: size)
    body
  }
})

/// Title page of the document.
///
/// Title is read directly from the `document.title` metadata.
///
/// - subtitle (content): Description immediately besides the title
/// - primary (content): Content below the title
/// - secondary (content): Content below the primary description
/// -> content
#let title-page(
  subtitle: none,
  primary: none,
  secondary: none,
) = {
  set page(numbering: none)
  set text(font: heading-font)
  set par(first-line-indent: 0em, hanging-indent: 0em)

  v(5%)

  set par(spacing: 1em, leading: 0.25em, justify: false)
  _fit(upper(context document.title))
  if subtitle != none {
    text(size: 2em, subtitle)
  }
  v(2em, weak: true)
  line(length: 90%)
  set par(leading: 0.5em)
  v(2em, weak: true)
  text(size: 1.5em, primary)
  v(0.5em)

  {
    set text(size: 1em)
    secondary
  }

  align(bottom, {
    context for author in document.author {
      upper(author)
    }
  })
}

/// Epigraphs / inspirational chapter quotes

/// Chapter beginning epigraph / inspirational quote.
///
/// - body (content): Quote body
/// - attribution (content): Author / attribution of the quote
/// -> content
#let epigraph(body, attribution: []) = {
  let attribution-formatted = {
    set text(size: 0.8em)
    attribution
  }
  let body-formatted = {
    v(0.5em)
    set text(size: 0.9em, hyphenate: false, costs: (runt: 1000%))
    align(left, {
      show: emph
      body
    })
  }

  align(
    right,
    block(
      width: 18em,
      quote(
        block: true,
        attribution: attribution-formatted,
        body-formatted,
      ),
    ),
  )
}
