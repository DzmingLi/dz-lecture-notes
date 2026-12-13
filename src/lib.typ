#import "content.typ": figure-flow, figure-style, math-style
#import "layout.typ": heading-style
#import "typography.typ": body-style, code-style, link-style

#import "cover.typ": title-page
#import "epigraph.typ": epigraph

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
  show: figure-style
  show: link-style
  show: math-style
  set page(margin: (bottom: 7%), header: none, numbering: "1")

  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    it
  }

  figure-flow(body)
}
