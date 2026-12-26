![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/glow-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/glow-debian)

<img src="glow-logo.png" alt="glow" width="210" align="right">

# glow for Debian and Ubuntu

> Fork of [dariogriffo/glow-debian](https://github.com/dariogriffo/glow-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts that produce **unofficial** Debian and
Ubuntu packages (`.deb`) of the latest [glow](https://github.com/charmbracelet/glow)
release, hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz).

Glow renders Markdown in the terminal, with pizzazz: styled headings,
tables, code highlighting, clickable links and (in Kitty, Ghostty, WezTerm
and other Kitty-graphics or Sixel terminals) inline images. Give it a file,
a directory, stdin, a URL or `github.com/owner/repo`, or run it bare for a
TUI that finds and lists the Markdown files around you.

```sh
glow README.md
glow                       # TUI: browse the Markdown files here
glow -p CHANGELOG.md       # through $PAGER (less -r by default)
glow github.com/charmbracelet/glow
```

Supported suites: Debian **bookworm, trixie, forky, sid** and Ubuntu **jammy,
noble, questing, resolute, stonking**. Architectures: **amd64, arm64, i386
and armhf** (upstream's x86_64, arm64, i386 and arm builds). Other
architectures are not built.

## How it is built

- **Upstream's release binaries, repackaged.** One `.deb` per architecture
  for every suite, versioned `<version>-<build>~griffo`, from upstream's
  `glow_<version>_Linux_<arch>.tar.gz`. They are static Go binaries, with
  upstream's man page and bash, fish and zsh completions.
- **Dependencies**: `less` (what `glow -p` pipes through unless `$PAGER`
  is set) and `ca-certificates` (fetching READMEs and URLs over HTTPS).
  The TUI's copy key uses OSC 52, and also `wl-clipboard`, `xclip` or
  `xsel` when one is installed, so those are only suggested.
- **Same name as the archive package**: Debian trixie/forky/sid and Ubuntu
  questing/resolute/stonking ship an older `glow`. This one has a higher
  version, so `apt install glow` upgrades it in place; no conflicts.
- **Tested before release**: each package is installed on jammy, bookworm,
  resolute and sid (arm64 and armhf under QEMU, i386 as a foreign
  architecture; over the archive's glow where there is one) and renders a
  sample document, directly, through the pager and from stdin.

## Install / Update

### The Debian way (apt)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install glow
```

### Manual installation

1. Download the `.deb` for your architecture from the
   [Releases](https://github.com/gaofengnan/glow-debian/releases) page.
2. Install it:

```sh
sudo apt install ./glow_*.deb
```

## Building locally

Requires Docker and `dpkg-dev`:

```sh
./build_debian.sh 3.1.0 1 all   # -> glow_3.1.0-1~griffo_{amd64,arm64,i386,armhf}.deb
./build_src.sh    3.1.0 1       # -> *.dsc / *.orig.tar.gz / *.debian.tar.xz
```

## How releases work

A scheduled workflow (`check-upstream.yml`) compares the latest glow release
with the latest release published here and, once upstream's four Linux
tarballs are attached, dispatches `release.yml`. That validates the upstream
licence (MIT), builds the four packages and the source package, smoke-tests
them and publishes a GitHub Release tagged `<version>+<build>`.

## Disclaimer

- This is an unofficial community packaging project, not affiliated with
  Charm or the glow project. For glow itself, see
  [charmbracelet/glow](https://github.com/charmbracelet/glow).
- This repo is not for glow bug reports, only for the Debian packaging.
- Inspired by the packaging approach of
  [neovim-debian](https://github.com/dariogriffo/neovim-debian).
