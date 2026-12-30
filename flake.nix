{
  description = "Chipper & Sons Lumber Co. (2013), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        chipper-and-sons-lumber-co = pkgs.callPackage ./package.nix { };
        default = chipper-and-sons-lumber-co;
      });

      overlays.default = final: _prev: {
        chipper-and-sons-lumber-co = final.callPackage ./package.nix { };
      };

      # programs.chipper-and-sons-lumber-co.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./chipper-and-sons-lumber-co} ${./make-zip}
          touch $out
        '';
      });
    };
}
