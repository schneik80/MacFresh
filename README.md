# MacFresh

Install script to quickly set up common software and settings on macOS. Heavily uses [Homebrew "brew" Package Management](https://brew.sh/).

### Instructions

Copy [this script](https://raw.githubusercontent.com/schneik80/MacFresh/main/macfresh.sh) to a new Mac home directory.

The apps it installs are listed in the [Brewfile](Brewfile). If the Brewfile is not next to the script, the script downloads it from this repository.

Ensure the script is marked as executable:

`$ chmod +x ./macfresh.sh`

Run as your normal user. Do not use `sudo`: Homebrew refuses to run as root, and the script will exit if it is.

`$ ./macfresh.sh`

The script stops to ask a few things along the way:

- to sign in to the App Store (`mas` can only install apps already purchased with your Apple ID)
- your git name and email, if they are not already set
- a passphrase for a new SSH key, if `~/.ssh/id_ed25519` does not exist
- GitHub sign-in through `gh auth login` (choose SSH and it offers to upload the key)
- whether to remove all pinned apps from the Dock
- your password, for the firewall and Touch ID settings

Each step is numbered as it runs, and a summary at the end lists what was done, what was already in place, what is left to do by hand, and what failed. The script is safe to run again.

To see what the script would do without changing anything, run a dry run:

`$ ./macfresh.sh --dry-run`

A dry run asks no questions. It checks what is already on the Mac, prints each command it would run, and with Homebrew present lists which Brewfile entries are missing.

Set `NO_COLOR=1` to turn off coloured output. To skip a step, comment out its line in the `STEPS` list at the bottom of the script.

## Dev Apps

- [git](https://formulae.brew.sh/formula/git) : Git command line
- [gh](https://formulae.brew.sh/formula/gh) : GitHub command line
- [git-flow](https://formulae.brew.sh/formula/git-flow) : Git tools for Flow workflows
- [git-extras](https://formulae.brew.sh/formula/git-extras) : Extra tools for Git
- [grip](https://formulae.brew.sh/formula/grip) : Open git README.md in a browser (Use with -b option to auto open
  browser)
- [glow](https://formulae.brew.sh/formula/glow) : Command line markdown with Pizzazz!
- [zed](https://formulae.brew.sh/cask/zed) : Zed code editor
- [desktop-plus](https://github.com/desktop-plus/desktop-plus) : Desktop Plus, a GitHub Desktop fork (installed from the `desktop-plus/tap` Homebrew tap)
- [python3](https://formulae.brew.sh/formula/python) : Python 3
- [pyenv](https://formulae.brew.sh/formula/pyenv) : Python environment manager
- [iterm2](https://formulae.brew.sh/formula/iterm2) : Terminal replacement with better ASCII character display
- [wget](https://formulae.brew.sh/formula/wget) : Tools to get stuff
- [node](https://formulae.brew.sh/formula/node) : Node Development tools (includes npm)
- [uv](https://formulae.brew.sh/formula/uv) : Fast Python package and environment manager
- [shellcheck](https://formulae.brew.sh/formula/shellcheck) : Lint shell scripts
- [git-delta](https://formulae.brew.sh/formula/git-delta) : Readable git diffs (set as the git pager)
- [lazygit](https://formulae.brew.sh/formula/lazygit) : Terminal UI for git
- [orbstack](https://formulae.brew.sh/cask/orbstack) : Docker containers and Linux machines
- [claude](https://formulae.brew.sh/cask/claude) : Claude desktop app
- [claude-code](https://formulae.brew.sh/cask/claude-code) : Claude Code command line
- [autodesk-fusion](https://formulae.brew.sh/cask/autodesk-fusion) : Autodesk Fusion CAD/CAM
- [font-fira-code](https://formulae.brew.sh/cask/font-fira-code) : Fira Code font, set as the font in Zed and in a "MacFresh" iTerm2 profile

## Standard Apps

- [MAS](https://formulae.brew.sh/formula/mas) : CLI tool to install Mac App Store apps
- [Google Chrome](https://www.google.com/chrome/) : Google Chrome
- [Dropbox](https://www.dropbox.com) : Dropbox
- [Slack](https://slack.com) : Slack
- [Zoom](https://zoom.us) : Zoom
- [Microsoft Office 365](https://www.office.com) : Office
- [Draw.io](https://www.drawio.com) : Diagramming
- [Transmission](https://transmissionbt.com) : Torrent Client
- [ffmpeg](https://formulae.brew.sh/formula/ffmpeg) : MPEG utilities
- [VLC](https://www.videolan.org/vlc/) : VLC Media Player
- [discord](https://discord.com) : Voice and Chat
- [graphviz](https://graphviz.org) : Graphing Library
- [pandoc](https://pandoc.org) : Document utilities
- [bitwarden-cli](https://formulae.brew.sh/formula/bitwarden-cli) : Command line tools for Bitwarden (run as `bw`)
- [speedtest-cli](https://formulae.brew.sh/formula/speedtest-cli) : Command line speed test utility
- [wifi-password](https://formulae.brew.sh/formula/wifi-password) : Display current SSID password
- [btop](https://formulae.brew.sh/formula/btop) : Activity monitor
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
- [hstr](https://formulae.brew.sh/formula/hstr) : Command history search (run as `hstr`)
- [fastfetch](https://formulae.brew.sh/formula/fastfetch) : System Info
- [ripgrep](https://formulae.brew.sh/formula/ripgrep) : Fast text search (run as `rg`)
- [fd](https://formulae.brew.sh/formula/fd) : Fast file find
- [bat](https://formulae.brew.sh/formula/bat) : `cat` with syntax highlighting
- [eza](https://formulae.brew.sh/formula/eza) : Modern `ls` (aliased to `ls` and `la`)
- [zoxide](https://formulae.brew.sh/formula/zoxide) : Smarter `cd` (takes over `cd`, adds `cdi`)
- [jq](https://formulae.brew.sh/formula/jq) : JSON on the command line
- [rectangle](https://formulae.brew.sh/cask/rectangle) : Window snapping
- [stats](https://formulae.brew.sh/cask/stats) : Menu bar system monitor
- [jordanbaird-ice](https://formulae.brew.sh/cask/jordanbaird-ice) : Menu bar manager
- [tailscale-app](https://formulae.brew.sh/cask/tailscale-app) : Private network between your devices
- [the-unarchiver](https://formulae.brew.sh/cask/the-unarchiver) : Open any archive
- [appcleaner](https://formulae.brew.sh/cask/appcleaner) : Fully uninstall apps

## Mac App Store Apps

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
- Bitwarden Password Manager
- Microsoft Remote Desktop

## Common Settings

- Show filename extensions by default
- Enable tap-to-click (built-in and Bluetooth trackpads)
- Expand the save panel by default
- Automatically quit printer app once the print jobs complete
- Enable full keyboard access for all controls (e.g. enable Tab in modal dialogs)
- Enable subpixel font rendering on non-Apple LCDs
- Show icons for hard drives, servers, and removable media on the desktop
- Use column view in all Finder windows by default
- Avoid the creation of .DS_Store files on network volumes
- Speed up Mission Control animations and grouping windows by application
- Setting Dock to auto-hide and removing the auto-hiding delay
- Prevent Time Machine from prompting to use new hard drives as backup volume
- Fast key repeat (press-and-hold accents stay on)
- Turn off autocorrect, smart quotes and smart dashes
- Finder: show path bar and status bar, search the current folder, folders on top, show `~/Library`
- Save screenshots to `~/Screenshots`
- Hide recent apps in the Dock
- Optionally remove all pinned apps from the Dock
- Turn on the firewall (asks for your password)
- Allow Touch ID for `sudo` (asks for your password)

## Shell Profile

The script adds these to `~/.zshrc`:

- `top` runs `btop`
- `ls` and `la` run `eza`
- `cd` is handled by zoxide (`z`), and `cdi` is the interactive picker (`zi`)
- fzf key bindings and completion

## Git Settings

- Name and email are asked for if not already set
- Default branch `main`, rebase on pull
- `delta` as the diff pager
- A new `ed25519` SSH key, stored in the macOS keychain, and GitHub sign-in with `gh`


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