# DZ Lecture Notes

`dz-lecture-notes` 是用于排版中文和英文讲义的 Typst 纸版模板。页眉外侧显示文档名（`document.title`），内侧显示当前章号和章名，如「§ 1　信息的表示」。若章名与文档名相同，只显示一次。页眉下方有一条与正文等宽的 0.4 pt 横线。未编号的标题只显示名称。页码位于页脚中央。章首页显示新章名，封面留白。正文行间留白为 0.75 em，段间距为 1.5 em（默认字号下为 16.5 pt）。列表和图表采用 Typst 的默认样式。

![章首页预览](thumbnail.png)

模板实现在 [template.typ](template.typ)。

## 创建讲义

在仓库根目录用 Nix 构建模板包，再用 Typst 创建讲义。

```sh
package_path=$(nix build .#typst-package --no-link --print-out-paths)
mincho=$(nix build .#trw-ud-mincho --no-link --print-out-paths)
typst init --package-path "$package_path" @local/dz-lecture-notes:0.1.0 my-notes
typst compile --package-path "$package_path" --font-path "$mincho/share/fonts" my-notes/main.typ
```

在 `main.typ` 里设置书名 `document.title` 和全书作者 `document.author`，用 `=` 开始一章，用 `==` 开始一节。`#show: style` 应用版式，`#title-page()` 生成封面。

在需要章内目录的一级标题后写 `#chapter-contents()`。目录沿用此处正文的字体和字号，列出本章的二级标题及页码，点击即可跳转。没有二级标题时不占空间。在 bundle 中可传入 `scope: <print-edition>` 将目录限定在纸版文档内。

公式默认无编号。给公式加上 `<formula>` 标签后，可用 `#link(<formula>)[上式]` 创建跳转链接。

中文正文和标题使用 TRW UDMincho，中文粗体使用 Noto Serif CJK SC 的粗字重。西文正文使用 Libertinus Serif，标题使用 Libertinus Sans。各级标题沿用 Typst 的默认字号。数学公式使用 New Computer Modern Math。

## 用 Typix 构建

在仓库根目录执行 `nix build`，示例 PDF 会出现在 `result`。编译器和字体由 `flake.lock` 固定。

其他 flake 可以把本仓库作为输入，将 `inputs.dz-lecture-notes.packages.${system}.typst-package` 指定为 `TYPST_PACKAGE_PATH`，将 `trw-ud-mincho` 输出的 `share/fonts` 加入 Typix 的 `fontPaths`，然后在 Typst 中导入 `@local/dz-lecture-notes:0.1.0`。

## 来源与许可

模板由 [Mousse Notes](https://github.com/dogeystamp/mousse-notes) 的代码演变而来，采用 MIT-0 许可。详见 [LICENSE](LICENSE)。
