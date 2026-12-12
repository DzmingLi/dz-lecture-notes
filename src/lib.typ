#import "@preview/cuti:0.4.0": show-cn-fakebold
#import "content.typ": figure-flow, figure-style, math-style
#import "layout.typ": heading-style, page-style
#import "typography.typ": body-style, code-style, link-style

#import "cover.typ": title-page
#import "epigraph.typ": epigraph

/// Apply the print template to a document.
#let style(body, chapter-outline: false) = {
  show: body-style
  show: show-cn-fakebold
  show: heading-style.with(chapter-outline: chapter-outline)
  show: code-style
  show: figure-style
  show: page-style
  show: link-style
  show: math-style

  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    it
  }

  figure-flow(body)
}
