# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.chipper-and-sons-lumber-co;
in
{
  options.programs.chipper-and-sons-lumber-co = {
    enable = lib.mkEnableOption "Chipper & Sons Lumber Co. (2013), with Wine. The game itself is added afterwards, with `chipper-and-sons-lumber-co install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/ChipperAndSonsLumberCo";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/chipper-and-sons-lumber-co.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.chipper-and-sons-lumber-co) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
