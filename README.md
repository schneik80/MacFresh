# MacFresh

Install script to quickly set up common software and settings on macOS. Heavily uses [Homebrew "brew" Package Management](https://brew.sh/).

## Quick Start

Open Terminal on the new Mac and paste one line. Nothing needs to be downloaded first.

See what it would do, without changing anything:

```
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/schneik80/MacFresh/main/macfresh.sh)" macfresh --dry-run
```

Run the full setup:

```
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/schneik80/MacFresh/main/macfresh.sh)"
```

Run as your normal user. Do not use `sudo`: Homebrew refuses to run as root, and the script will exit if it is.

### Options

| Option | What it does |
| --- | --- |
| `--dry-run`, `-n` | Show what would be done without changing anything |
| `--help`, `-h` | Show usage |

With the one-line form, put the word `macfresh` before any option, as in the dry run example above. zsh takes the first word after the script as its name, so an option placed first would be swallowed.

Set `NO_COLOR=1` in front of the command to turn off coloured output.

### Run from a copy

To change the app list or skip steps, clone the repository and run the script from it:

```
git clone https://github.com/schneik80/MacFresh.git
cd MacFresh
./macfresh.sh --dry-run
./macfresh.sh
```

- The apps are listed in the [Brewfile](Brewfile). Edit it to add or remove apps.
- To skip a step, comment out its line in the `STEPS` list at the bottom of `macfresh.sh`.
- If the Brewfile is not next to the script, the script downloads it from this repository.

## What to Expect

The script runs 11 numbered steps:

1. Xcode command line tools
2. Homebrew
3. Oh My Zsh
4. Apps from the Brewfile
5. Git
6. SSH key and GitHub
7. Shell profile
8. Editor and terminal font
9. macOS preferences
10. Security settings
11. Default apps

It stops to ask a few things along the way:

- to sign in to the App Store (`mas` can only install apps already purchased with your Apple ID)
- your git name and email, if they are not already set
- a passphrase for a new SSH key, if `~/.ssh/id_ed25519` does not exist
- GitHub sign-in through `gh auth login` (choose SSH and it offers to upload the key)
- whether to remove all pinned apps from the Dock
- your password, for the firewall and Touch ID settings

A summary at the end lists what was done, what was already in place, what is left to do by hand, and what failed. The script is safe to run again.

### Dry run

A dry run asks no questions. It checks what is already on the Mac, prints each command it would run, and with Homebrew present lists which Brewfile entries are missing.

## Dev Tools

- [git](https://formulae.brew.sh/formula/git) : Git command line
- [gh](https://formulae.brew.sh/formula/gh) : GitHub command line
- [git-flow](https://formulae.brew.sh/formula/git-flow) : Git tools for Flow workflows
- [git-extras](https://formulae.brew.sh/formula/git-extras) : Extra tools for Git
- [git-delta](https://formulae.brew.sh/formula/git-delta) : Readable git diffs (set as the git pager)
- [lazygit](https://formulae.brew.sh/formula/lazygit) : Terminal UI for git
- [grip](https://formulae.brew.sh/formula/grip) : Open git README.md in a browser (Use with -b option to auto open
  browser)
- [glow](https://formulae.brew.sh/formula/glow) : Command line markdown with Pizzazz!
- [python3](https://formulae.brew.sh/formula/python) : Python 3
- [pyenv](https://formulae.brew.sh/formula/pyenv) : Python environment manager
- [uv](https://formulae.brew.sh/formula/uv) : Fast Python package and environment manager
- [node](https://formulae.brew.sh/formula/node) : Node Development tools (includes npm)
- [wget](https://formulae.brew.sh/formula/wget) : Tools to get stuff
- [shellcheck](https://formulae.brew.sh/formula/shellcheck) : Lint shell scripts

## Dev Apps

- [zed](https://formulae.brew.sh/cask/zed) : Zed code editor
- [desktop-plus](https://github.com/desktop-plus/desktop-plus) : Desktop Plus, a GitHub Desktop fork (installed from the `desktop-plus/tap` Homebrew tap)
- [iterm2](https://formulae.brew.sh/cask/iterm2) : Terminal replacement with better ASCII character display
- [orbstack](https://formulae.brew.sh/cask/orbstack) : Docker containers and Linux machines
- [claude](https://formulae.brew.sh/cask/claude) : Claude desktop app
- [claude-code](https://formulae.brew.sh/cask/claude-code) : Claude Code command line
- [autodesk-fusion](https://formulae.brew.sh/cask/autodesk-fusion) : Autodesk Fusion CAD/CAM
- [font-fira-code](https://formulae.brew.sh/cask/font-fira-code) : Fira Code font

## Command Line Tools

- [mas](https://formulae.brew.sh/formula/mas) : CLI tool to install Mac App Store apps
- [ffmpeg](https://formulae.brew.sh/formula/ffmpeg) : MPEG utilities
- [graphviz](https://formulae.brew.sh/formula/graphviz) : Graphing Library
- [pandoc](https://formulae.brew.sh/formula/pandoc) : Document utilities
- [bitwarden-cli](https://formulae.brew.sh/formula/bitwarden-cli) : Command line tools for Bitwarden (run as `bw`)
- [speedtest-cli](https://formulae.brew.sh/formula/speedtest-cli) : Command line speed test utility
- [wifi-password](https://formulae.brew.sh/formula/wifi-password) : Display current SSID password
- [btop](https://formulae.brew.sh/formula/btop) : Activity monitor (aliased to `top`)
- [nmap](https://formulae.brew.sh/formula/nmap) : Network map
- [rename](https://formulae.brew.sh/formula/rename) : Rename
- [fzf](https://formulae.brew.sh/formula/fzf) : Fuzzy find
- [byobu](https://formulae.brew.sh/formula/byobu) : Terminal super tools
- [ranger](https://formulae.brew.sh/formula/ranger) : A cli file manager
- [tree](https://formulae.brew.sh/formula/tree) : Visualize filesystem hierarchy
- [ncdu](https://formulae.brew.sh/formula/ncdu) : Disk usage reports and large file navigation
- [lnav](https://formulae.brew.sh/formula/lnav) : Log file navigation
- [ctop](https://formulae.brew.sh/formula/ctop) : Docker container monitor
- [duti](https://formulae.brew.sh/formula/duti) : Select default apps for documents and URL schemes on macOS
- [lftp](https://formulae.brew.sh/formula/lftp) : CLI ftp
- [hstr](https://formulae.brew.sh/formula/hstr) : Command history search
- [fastfetch](https://formulae.brew.sh/formula/fastfetch) : System Info
- [ripgrep](https://formulae.brew.sh/formula/ripgrep) : Fast text search (run as `rg`)
- [fd](https://formulae.brew.sh/formula/fd) : Fast file find
- [bat](https://formulae.brew.sh/formula/bat) : `cat` with syntax highlighting
- [eza](https://formulae.brew.sh/formula/eza) : Modern `ls` (aliased to `ls` and `la`)
- [zoxide](https://formulae.brew.sh/formula/zoxide) : Smarter `cd` (takes over `cd`, adds `cdi`)
- [jq](https://formulae.brew.sh/formula/jq) : JSON on the command line

## General Apps

- [google-chrome](https://formulae.brew.sh/cask/google-chrome) : Google Chrome
- [dropbox](https://formulae.brew.sh/cask/dropbox) : Dropbox
- [slack](https://formulae.brew.sh/cask/slack) : Slack
- [zoom](https://formulae.brew.sh/cask/zoom) : Zoom
- [microsoft-office](https://formulae.brew.sh/cask/microsoft-office) : Microsoft Office 365
- [drawio](https://formulae.brew.sh/cask/drawio) : Draw.io diagramming
- [miro](https://formulae.brew.sh/cask/miro) : Miro online whiteboard
- [transmission](https://formulae.brew.sh/cask/transmission) : Torrent Client
- [vlc](https://formulae.brew.sh/cask/vlc) : VLC Media Player
- [discord](https://formulae.brew.sh/cask/discord) : Voice and Chat
- [raspberry-pi-imager](https://formulae.brew.sh/cask/raspberry-pi-imager) : Write Raspberry Pi OS images to SD cards
- [rectangle](https://formulae.brew.sh/cask/rectangle) : Window snapping
- [stats](https://formulae.brew.sh/cask/stats) : Menu bar system monitor
- [jordanbaird-ice](https://formulae.brew.sh/cask/jordanbaird-ice) : Menu bar manager
- [tailscale-app](https://formulae.brew.sh/cask/tailscale-app) : Private network between your devices
- [the-unarchiver](https://formulae.brew.sh/cask/the-unarchiver) : Open any archive
- [appcleaner](https://formulae.brew.sh/cask/appcleaner) : Fully uninstall apps

## Mac App Store Apps

These install only if they were already purchased with the signed-in Apple ID.

- Pixelmator Pro : Image Editing
- Mirror Magnet : Overlay camera on screen
- Caffeinated : Anti Sleep App
- Ulysses : Writing App
- Yoink : Improved Drag and Drop
- Archiver 3 : Work with file archives
- Screenium 3 : Capture your screen as video
- Cinch : Snap windows in different arrangements
- Graphic : Vector Drawing
- Vector 3 : Record & Edit Audio
- Pixea : Image viewing
- Bitwarden : Password Manager
- Microsoft Remote Desktop : Connect to Windows PCs

## Shell

- [Oh My Zsh](https://ohmyz.sh), with the [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) plugins
- Homebrew is loaded from `~/.zprofile`

The script adds these to `~/.zshrc`:

- `top` runs `btop`
- `ls` and `la` run `eza`
- `cd` is handled by zoxide (`z`), and `cdi` is the interactive picker (`zi`)
- fzf key bindings and completion

## Git and GitHub

- Name and email are asked for if not already set
- Default branch `main`, rebase on pull, `nano` as the commit editor, command autocorrect
- `delta` as the diff pager
- A new `ed25519` SSH key, stored in the macOS keychain
- GitHub sign-in with `gh`
- A `~/Source` folder for your repositories

## Fonts and Default Apps

- Fira Code is set as the font in Zed, unless Zed already has a settings file
- Fira Code is set in a "MacFresh" iTerm2 profile, which becomes the default profile
- Zed opens `.md`, `.mmd`, `.mermaid`, `.dot`, `.sh`, `.py`, `.xml`, `.nc` and `.gcode` files

## macOS Settings

Keyboard, trackpad and typing

- Enable tap-to-click (built-in and Bluetooth trackpads)
- Enable full keyboard access for all controls (e.g. enable Tab in modal dialogs)
- Fast key repeat (press-and-hold accents stay on)
- Turn off autocorrect, smart quotes and smart dashes

Finder

- Show filename extensions
- Show the path bar and status bar
- Search the current folder by default
- Keep folders on top
- Show `~/Library`
- Show icons for hard drives, servers, and removable media on the desktop
- Use column view in all Finder windows
- Avoid the creation of .DS_Store files on network volumes

Dock and Mission Control

- Auto-hide the Dock with no delay
- Hide recent apps in the Dock
- Optionally remove all pinned apps from the Dock
- Speed up Mission Control animations and group windows by application

Save, print and screenshots

- Expand the save and print panels by default
- Automatically quit the printer app once the print jobs complete
- Save screenshots to `~/Screenshots`

Display and backups

- Enable subpixel font rendering on non-Apple LCDs
- Prevent Time Machine from prompting to use new hard drives as backup volume

Security (asks for your password)

- Turn on the firewall
- Allow Touch ID for `sudo`

## pyenv

export pyenv variables to .zprofile

```
echo 'export PYENV_ROOT="$HOME/.pyenv"' >> ~/.zprofile
echo 'export PATH="$PYENV_ROOT/bin:$PATH"' >> ~/.zprofile
echo 'eval "$(pyenv init --path)"' >> ~/.zprofile
echo 'export PYENV_ROOT="$HOME/.pyenv"' >> ~/.profile
echo 'export PATH="$PYENV_ROOT/bin:$PATH"' >> ~/.profile
echo 'eval "$(pyenv init --path)"' >> ~/.profile
echo 'eval "$(pyenv init -)"' >> ~/.zshrc
This comes directly from the provided ~/.pyenv/README so I guess it should have been

```

install python

```
pyenv install 3.13.3 or latest
pyenv global
```
