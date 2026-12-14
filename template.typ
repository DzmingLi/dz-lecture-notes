#let body-font = ("Libertinus Serif", "TRW UDMincho", "Noto Serif CJK SC")
#let heading-font = ("Libertinus Sans", "TRW UDMincho", "Noto Sans CJK SC")

/// Place after a chapter heading to list its sections in the surrounding body style.
#let chapter-contents(scope: none) = context {
  let chapters = selector(heading.where(level: 1))
  let sections = selector(heading.where(level: 2, outlined: true))
  if scope != none {
    chapters = chapters.within(scope)
    sections = sections.within(scope)
  }
  let start = here()
  let next = query(chapters.after(start)).first(default: none)
  sections = sections.after(start)
  if next != none {
    sections = sections.before(next.location())
  }
  if query(sections).len() == 0 {
    return
  }

  block(above: 1em, below: 2em + 4pt, outline(title: none, target: sections, indent: 0pt))
}

#let running-header(chapters) = context {
  let location = here()
  let page-num = location.page()
  // The header precedes the chapter heading even on its opening page.
  let next = query(chapters.after(location)).first(default: none)
  let chapter = if next != none and next.location().page() == page-num {
    next
  } else {
    query(chapters.before(location)).last(default: none)
  }

  set text(font: heading-font, size: 11pt, weight: "regular")
  let even = calc.even(page-num)
  let title = if chapter != none {
    if chapter.outlined and chapter.numbering != none {
      [§ #numbering(chapter.numbering, ..counter(heading).at(chapter.location()))]
      h(0.6em)
    }
    chapter.body
  }
  place(bottom, stack(
    spacing: 2pt,
    if chapter == none {
      align(if even { left } else { right }, document.title)
    } else if document.title == none or document.title == chapter.body {
      align(if even { right } else { left }, title)
    } else {
      let cells = if even { (document.title, title) } else { (title, document.title) }
      grid(columns: (1fr, 1fr), column-gutter: 1em, align: (left, right), ..cells)
    },
    line(length: 100%, stroke: 0.4pt),
  ))
}

/// Apply the print template. In a bundle, heading-scope can select the print document.
#let style(body, heading-scope: none) = {
  let chapters = selector(heading.where(level: 1))
  if heading-scope != none { chapters = chapters.within(heading-scope) }
  set page(numbering: "1", header: running-header(chapters), header-ascent: 22pt)
  set text(font: body-font)
  set par(justify: true, spacing: 1.5em, leading: 0.75em)
  show strong: set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))

  show raw: set block(
    fill: rgb("#f7f7f7"),
    inset: (left: 1em, top: 1em, bottom: 1em),
    above: 1em,
    below: 1em,
    width: 100%,
  )
  show raw.where(block: true): set text(size: 0.8em)

  show math.equation: set text(font: "New Computer Modern Math")
  show math.equation.where(block: true): set block(breakable: true, above: 11pt, below: 11pt)

  set heading(numbering: "1.1")
  show heading: set text(font: heading-font, hyphenate: false, weight: "regular")
  show heading: set par(justify: false)

  show heading.where(level: 1): set heading(supplement: "Chapter")
  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    pagebreak(weak: true)
    align(center, block(width: 100%, {
      emph(it.body)
      if it.outlined and it.numbering != none {
        v(0.9em, weak: true)
        text(size: 12pt, emph[
          #smallcaps[Chapter] #context counter(heading).display(it.numbering)
        ])
      }
    }))
  }

  show heading.where(level: 2): it => block({
    if it.outlined and it.numbering != none {
      context counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
    box(width: 1fr, align(right, line(
      length: 100% - 0.8em,
      start: (0%, -0.225em),
      stroke: (paint: black, cap: "round", thickness: 0.75pt),
    )))
  })

  body
}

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
  set page(numbering: none, header: none)
  set text(font: heading-font)

  v(5%)

  set par(spacing: 1em, leading: 0.25em, justify: false)
  text(size: 4em, upper(context document.title))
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
