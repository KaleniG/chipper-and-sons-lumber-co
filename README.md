<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Chipper & Sons Lumber Co.</h1>

*Chipper & Sons Lumber Co.* (2013) by Scott Cawthon is about a young beaver who plants trees, builds
things from them and sells them. It is the game whose characters were called creepy, which gave him
the idea for *Five Nights at Freddy's*. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Chipper and Sons Lumber Co..7z`. It is not in the git repository; the zip version
of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Chipper and Sons Lumber Co..exe` | `0de2af42fd2a225fa506fa62da3696c8a630c2401cfadc77f0f146713a31dd58` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/chipper-and-sons-lumber-co -- install ~/Downloads/"Chipper and Sons Lumber Co..7z"
nix run github:KaleniG/chipper-and-sons-lumber-co
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.chipper-and-sons-lumber-co = {
  url = "github:KaleniG/chipper-and-sons-lumber-co";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.chipper-and-sons-lumber-co.nixosModules.default ];
programs.chipper-and-sons-lumber-co.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.chipper-and-sons-lumber-co.homeManagerModules.default ];
programs.chipper-and-sons-lumber-co.enable = true;
```

Rebuild, then install the game itself once:

```sh
chipper-and-sons-lumber-co install ~/Downloads/"Chipper and Sons Lumber Co..7z"
```

After that, *Chipper & Sons Lumber Co.* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.chipper-and-sons-lumber-co = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/ChipperAndSonsLumberCo"
                      # null: ~/.local/share/chipper-and-sons-lumber-co
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.chipper-and-sons-lumber-co`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland gcc-mingw-w64-i686 libxrandr-dev zenity
```

Then, in the folder with this README:

```sh
./chipper-and-sons-lumber-co install    # with the file or a folder behind it, if it is somewhere else
./chipper-and-sons-lumber-co menu       # adds it to your app menu
./chipper-and-sons-lumber-co            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland mingw32-gcc libXrandr-devel zenity
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland mingw-w64-gcc libxrandr zenity
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `i686-w64-mingw32-gcc`. Then use the
same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Chipper and Sons Lumber Co..exe`. Not tested
here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

It is played with the mouse. Escape or Alt + F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `chipper-and-sons-lumber-co play` or `chipper-and-sons-lumber-co
window`. The window is exactly as large as the game's picture, 800x500 points; for another size, put
it behind, for example `chipper-and-sons-lumber-co window 1200x750`. The window needs a desktop with
Wayland.

All commands:

```
chipper-and-sons-lumber-co                  start the game; asks whether to use full screen or a window
chipper-and-sons-lumber-co play             start it in full screen
chipper-and-sons-lumber-co window [SIZE]    start it in a window, 800x500 if you don't say how large
chipper-and-sons-lumber-co install [FILE]   set everything up
chipper-and-sons-lumber-co menu             add the game to the app menu (not needed on NixOS)
chipper-and-sons-lumber-co status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/chipper-and-sons-lumber-co`; to keep it
somewhere else, set `CHIPPERANDSONSLUMBERCO_DIR` to that folder, or `gameFolder` on [NixOS](#nixos).
To remove everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/chipper-and-sons-lumber-co.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/chipper-and-sons-lumber-co.png`.

## How it works

The game gets a Wine folder of its own, and its file is not changed.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**The mouse.** The engine of this game can draw a mouse pointer of its own. Then it holds the real
mouse in the middle of the screen and moves the pointer by as much as the mouse moves away from
there. With a mouse that only knows places, as in a virtual machine, it doesn't move at all.
`mouse/start.c` starts the game with `mouse/mouse.c` loaded into it, which puts the pointer where
the mouse is. This only changes the game in memory.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/chipper-and-sons-lumber-co/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.

`./make-zip "Chipper and Sons Lumber Co..7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
