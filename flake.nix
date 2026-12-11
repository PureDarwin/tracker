{
  description = "PureDarwin tracker: what is planned for which release, and where it stands";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }: let
    systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      # the tracker as static HTML, the same mdBook and theme as the PureDarwin documentation
      book = pkgs.stdenvNoCC.mkDerivation {
        pname = "puredarwin-tracker";
        version = "0-unstable";
        src = self;
        nativeBuildInputs = [ pkgs.mdbook ];
        installPhase = ''
          mdbook build --dest-dir "$out"
        '';
      };
      default = self.packages.${system}.book;

      serve = pkgs.writeShellApplication {
        name = "serve-puredarwin-tracker";
        runtimeInputs = [ pkgs.mdbook ];
        text = ''
          exec mdbook serve --hostname 127.0.0.1 --port "''${PORT:-3001}" "$@"
        '';
      };
    });

    apps = forAllSystems (system: {
      default = {
        type = "app";
        program = "${self.packages.${system}.serve}/bin/serve-puredarwin-tracker";
      };
    });
  };
}
