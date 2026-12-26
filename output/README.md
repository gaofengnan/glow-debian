# glow

> Fork of [dariogriffo/glow-debian](https://github.com/dariogriffo/glow-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Render Markdown on the command line, with pizzazz.**

```sh
glow README.md                    # render a file
glow                              # TUI: browse the Markdown files here
glow docs/                        # TUI rooted at a directory
glow github.com/charmbracelet/glow   # a repository's README
curl -s https://example.com/x.md | glow -   # from stdin
glow -p CHANGELOG.md              # through $PAGER (less -r by default)
glow -s light -w 80 notes.md      # style and word-wrap width
glow config                       # edit ~/.config/glow/glow.yml in $EDITOR
```

Images render inline in terminals with the Kitty graphics protocol or
Sixel (`--images=false` to turn them off); remote images stay off unless
`loadRemoteImages: true` is set in the config.

The TUI's copy key uses OSC 52, plus `wl-clipboard`, `xclip` or `xsel`
when one is installed (suggested, not required). The man page and
completions for bash, fish and zsh are installed. This package upgrades
the older `glow` from the Debian and Ubuntu archives in place.

**[Upstream project](https://github.com/charmbracelet/glow)**
