#import "constants.typ": FONTS, LEADING

#let heading-color = rgb("#214e72")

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
  set text(font: FONTS.body, size: 10pt, weight: "regular")
  set par(first-line-indent: 0pt, justify: false)
  v(1em, weak: true)
  outline(title: none, target: sections, indent: 0pt)
}

/// Section heading style
#let heading-style(chapters, sections, chapter-outline, body) = {
  // Match the hierarchy of 11 pt lecture notes, with upright numbering.
  let heading-func = (size, above, below, it) => {
    set text(size: size)
    set text(fill: heading-color) if it.level == 2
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
      text(fill: heading-color, {
        text(size: 17.28pt, emph(it.body))
        if it.outlined {
          emph[
            #v(0.9em, weak: true)
            #if it.numbering != none and it.outlined {context [
              #set text(size: 12pt)
              #smallcaps[Chapter] #counter(heading).display(it.numbering)
            ]}
          ]
        }
      }),
    )
    if chapter-outline {
      chapter-contents(it, chapters, sections)
    }
    v(LEADING * 4, weak: true)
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
      font: FONTS.heading,
      hyphenate: false,
      weight: "regular",
    )
    if it.level >= 4 { heading-func(11pt, 17pt, 8pt, it) } else { it }
  }
  set heading(numbering: "1.1")

  body
}

#let _footer(chapters) = context {
  let location = here()
  let physical-page = location.page()
  let cover = query(<__dz_notes_cover>).first(default: none)
  if cover != none and cover.location().page() == physical-page {
    return
  }

  let upcoming = query(chapters.after(location)).first(default: none)
  let chapter = if upcoming != none and upcoming.location().page() == physical-page {
    upcoming
  } else {
    query(chapters.before(location)).last(default: none)
  }

  set text(
    font: FONTS.heading,
    size: 9pt,
    weight: "regular",
    fill: rgb("#465366"),
  )
  let title = if chapter != none { chapter.body } else { [] }
  let number = counter(page).display()
  let even = calc.even(physical-page)
  let columns = if even { (auto, 1fr) } else { (1fr, auto) }
  let cells = if even { (number, title) } else { (title, number) }
  stack(
    spacing: 3pt,
    line(length: 100%, stroke: 0.35pt + rgb("#d7dfe7")),
    grid(columns: columns, column-gutter: 1em, align: (left, right), ..cells),
  )
}

#let page-style(chapters, body) = {
  set page(
    margin: (bottom: 7%),
    header: none,
    footer: _footer(chapters),
  )
  body
}
