{
  description = "DZ Lecture Notes Typst template and reproducible example";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/f20cd90e28fe0403873f473b29e42662cd86e8c4";
    typix.url = "github:loqusion/typix/57e5555037f69e3e5c782125121bc6a27d9f53ff";
    typix.inputs.nixpkgs.follows = "nixpkgs";
    font-sources = {
      url = "github:DzmingLi/nur-packages/7250a05c31a382f55ca2139f4e4ab9ef3b332102";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, typix, font-sources }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      manifest = (builtins.fromTOML (builtins.readFile ./typst.toml)).package;
    in {
      packages = nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          typixLib = typix.mkLib pkgs;
          trw-ud-mincho = pkgs.callPackage (font-sources + "/pkgs/TRWUDMincho") {};
          typst-package = pkgs.linkFarm manifest.name {
            "local/${manifest.name}/${manifest.version}" = self;
          };
          example = typixLib.buildTypstProject {
            src = ./template;
            fontPaths = map (font: "${font}/share/fonts") (with pkgs; [
              trw-ud-mincho noto-fonts noto-fonts-cjk-serif noto-fonts-cjk-sans
              newcomputermodern libertinus dejavu_fonts
            ]);
            emojiFont = null;
            TYPST_PACKAGE_PATH = typst-package;
            SOURCE_DATE_EPOCH = "1";
            typstCompileCommand = "typst compile --ignore-system-fonts --creation-timestamp 1";
          };
        in {
          inherit typst-package trw-ud-mincho example;
          default = example;
        });
    };
}
