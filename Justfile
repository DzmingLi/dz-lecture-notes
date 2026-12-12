root := justfile_directory()

export TYPST_ROOT := root

[private]
default:
  @just --list --unsorted

# Render the sample chapter opening.
thumbnail:
  mkdir -p doc
  sed '1s|^.*$|#import "/src/lib.typ": style, title-page|' template/main.typ > doc/main.typ
  typst compile --format png --pages 2 --ppi 144 doc/main.typ thumbnail.png

package target:
  ./scripts/package "{{target}}"

install: (package "@local")

uninstall:
  ./scripts/uninstall @local
