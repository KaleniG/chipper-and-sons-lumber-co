{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/ChipperAndSonsLumberCo".
  # null: ~/.local/share/chipper-and-sons-lumber-co
, gameFolder ? null
}:

let
  # Two small Windows programs that are loaded with the game, see the folder mouse
  helper = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "chipper-and-sons-lumber-co-helper";
    src = ./mouse;
    buildPhase = ''
      $CC -O2 -Wall -Wextra -static -o start.exe start.c
      $CC -O2 -Wall -Wextra -static -shared -o mouse.dll mouse.c
    '';
    installPhase = "install -Dm644 -t $out start.exe mouse.dll";
  };

  wrapperArgs = [
    "--set" "CHIPPERANDSONSLUMBERCO_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export CHIPPERANDSONSLUMBERCO_DIR="''${CHIPPERANDSONSLUMBERCO_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "chipper-and-sons-lumber-co";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./chipper-and-sons-lumber-co ./icon.png ./bars.c ./frame.c ./cover.c ./mouse ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "chipper-and-sons-lumber-co";
      desktopName = "Chipper & Sons Lumber Co.";
      comment = "A young beaver helps in the family's workshop";
      exec = "chipper-and-sons-lumber-co choose";
      icon = "chipper-and-sons-lumber-co";
      categories = [ "Game" ];
      startupWMClass = "chipper and sons lumber co..exe";
      actions.full = { name = "Play in Full Screen"; exec = "chipper-and-sons-lumber-co play"; };
      actions.window = { name = "Play in a Small Window"; exec = "chipper-and-sons-lumber-co window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 chipper-and-sons-lumber-co $out/bin/chipper-and-sons-lumber-co
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/chipper-and-sons-lumber-co.png
    install -Dm755 bars $out/libexec/chipper-and-sons-lumber-co/bars
    install -Dm755 frame.so $out/libexec/chipper-and-sons-lumber-co/frame.so
    install -Dm755 cover $out/libexec/chipper-and-sons-lumber-co/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/chipper-and-sons-lumber-co ${lib.escapeShellArgs wrapperArgs} --set CHIPPERANDSONSLUMBERCO_BARS $out/libexec/chipper-and-sons-lumber-co/bars --set CHIPPERANDSONSLUMBERCO_FRAME $out/libexec/chipper-and-sons-lumber-co/frame.so --set CHIPPERANDSONSLUMBERCO_COVER $out/libexec/chipper-and-sons-lumber-co/cover --set CHIPPERANDSONSLUMBERCO_HELPER ${helper}
  '';

  meta = {
    description = "Setup and launcher for Chipper & Sons Lumber Co. (2013) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/chipper-and-sons-lumber-co";
    license = lib.licenses.mit;
    mainProgram = "chipper-and-sons-lumber-co";
    platforms = [ "x86_64-linux" ];
  };
}
