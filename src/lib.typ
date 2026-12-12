#import "@preview/cuti:0.4.0": show-cn-fakebold
#import "content.typ": figure-flow, figure-style, math-style
#import "layout.typ": heading-style, page-style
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
  show: show-cn-fakebold
  show: heading-style.with(chapters, sections, chapter-outline)
  show: code-style
  show: figure-style
  show: page-style.with(chapters)
  show: link-style
  show: math-style

  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    it
  }

  figure-flow(body)
}
