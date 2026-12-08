# thunar-actions

A collection of Thunar custom actions (right-click menu entries) for
audio and video conversion, images, archives, duplicate checks and file
comparison, plus a small wrapper that keeps them in Thunar's
`uca.xml` without overwriting the user's own actions.

## How it works

Thunar reads its custom actions from one file,
`~/.config/Thunar/uca.xml`. This project keeps every action in its own
file instead:

* system-wide actions in `$(ACTIONDIR)/uca.d/*.xml` (by default
  `/usr/local/share/Thunar-custom-actions`; `/usr/share/...` in the
  Debian package);
* the user's own actions in `~/.config/Thunar/uca.d/*.xml`.

Other packages can add actions of their own by installing files in the
system `uca.d` directory; the Debian package `devjam-science-thunar-actions`
does that for the lab's MATLAB and EyeLink actions.

The wrapper `thunar` is installed in place of the `thunar` command. Each
time Thunar starts, it writes `uca.xml` from `start.xml`, the system
actions, the user's actions and `stop.xml`, and then runs the real
Thunar binary (`THUNAR_REAL`, by default `/usr/bin/thunar.real`). Actions
added with Thunar's own "Configure custom actions" dialog end up in
`uca.xml` and are lost at the next start: put them in
`~/.config/Thunar/uca.d/` as a file of their own.

A menu entry "Thunar File Manager (super user)" starts Thunar as root
with `pkexec`.

## Actions and what they need

Most actions call other programs; an action whose program is missing
fails when it is used. Several call commands of
[devjam-tools](https://github.com/dev-jam/devjam-tools):

| Actions | Program |
| --- | --- |
| Convert audio to FLAC, MP3, OGG or WAV | pacpl |
| Convert audio channels, check FLAC files | `aud-convert-channels`, `check-flac` (devjam-tools) |
| Convert video (MKV, MP4, AVI), VIDEO_TS to ISO | `vid-convert-container`, `vid-convert-codec`, `convert-folder-to-video-iso` (devjam-tools) |
| Change FourCC to XVID | cfourcc |
| Media information | `mediainfo-gui-multi` (devjam-tools), mediainfo-gui |
| Extract the video from a motion photo (`MVIMG_*.jpg`) | `extract-microvideo` (devjam-tools) |
| Compress each file or folder to tar (zstd, gzip, lz4) | `tar-all-files` (devjam-tools), zenity |
| Duplicate and unique files | `check-*-fclones` (devjam-tools), fclones, zenity |
| Compare in Meld or Kompare | meld, kompare |
| Concatenate images into a matrix | montage (ImageMagick) |
| Find files, disk usage, rename | catfish, baobab, gprename |
| Terminal, open as root, links, clipboard | xfce4-terminal, exo-open, pkexec, xclip |

## Install

```sh
make install                                  # actions and the menu entry under /usr/local/share
make install PREFIX=/usr DESTDIR=/tmp/stage   # staged, for packaging
```

The wrapper is a separate target, because it has to take the place of
the `thunar` command:

```sh
make install-wrapper THUNAR_REAL=/usr/bin/thunar   # /usr/local/bin/thunar, ahead of /usr/bin in PATH
```

Without `DESTDIR`, `install-wrapper` refuses to replace a `thunar` that
is not the wrapper. Packages install it as `/usr/bin/thunar` and move
Thunar's own binary to `/usr/bin/thunar.real` (the Debian package does
this with `dpkg-divert`).

`make check` runs `sh -n` on the wrapper, and `xmllint` and
`desktop-file-validate` when they are installed.

## Packages

* Debian: `devjam-thunar-actions` in the apt repository
  <https://dev-jam.github.io/debian/>. Its packaging lives in
  <https://github.com/dev-jam/debian-devjam-sources/tree/main/devjam-thunar-actions>.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). The translated names and
comments in `applications/Thunar-su.desktop` come from Thunar's own
desktop entry (Xfce, GPL-2.0-or-later).
