{
  description = "macf - MAC Address Formatter";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: nixpkgs.legacyPackages.${system};

      macfPackage = pkgs: pkgs.stdenv.mkDerivation {
        pname = "macf";
        version = "0.1.0";
        src = ./.;
        buildPhase = ''
          $CC -o macf main.c
        '';
        installPhase = ''
          mkdir -p $out/bin $out/share/man/man1
          install -m755 macf $out/bin/macf
          install -m644 macf.1 $out/share/man/man1/macf.1
        '';
        meta = with pkgs.lib; {
          description = "Command-line utility for converting MAC addresses into different formats";
          homepage = "https://github.com/hexabyte8/macf";
          license = licenses.mit;
          mainProgram = "macf";
          platforms = platforms.all;
        };
      };
    in
    {
      packages = forAllSystems (system:
        let pkgs = pkgsFor system; in {
          default = macfPackage pkgs;
          macf = macfPackage pkgs;
        }
      );

      nixosModules.default = { config, lib, pkgs, ... }: {
        options.programs.macf.enable = lib.mkEnableOption "macf MAC address formatter";

        config = lib.mkIf config.programs.macf.enable {
          environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.macf
          ];
        };
      };
    };
}
