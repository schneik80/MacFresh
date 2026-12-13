# MacFresh

Install script to quickly set up common software and settings on macOS. Heavily uses [Homebrew "brew" Package Management](https://brew.sh/).

### Instructions

Copy [this script](https://raw.githubusercontent.com/schneik80/MacFresh/main/macfresh.sh) to a new Mac home directory.

Ensure the script is marked as executable:

`$ chmod +x ./macfresh.sh`

Run as your normal user. Do not use `sudo`: Homebrew refuses to run as root, and the script will exit if it is.

`$ ./macfresh.sh`

Sign in to the App Store before the Mac App Store step. `mas` can only install apps already purchased with your Apple ID.

Anything that fails to install is listed in a summary at the end, and the script is safe to run again.

## Dev Apps

- [git](https://formulae.brew.sh/formula/git) : Git command line
- [gh](https://formulae.brew.sh/formula/gh) : GitHub command line
- [git-flow](https://formulae.brew.sh/formula/git-flow) : Git tools for Flow workflows
- [git-extras](https://formulae.brew.sh/formula/git-extras) : Extra tools for Git
- [grip](https://formulae.brew.sh/formula/grip) : Open git README.md in a browser (Use with -b option to auto open
  browser)
- [glow](https://formulae.brew.sh/formula/glow) : Command line markdown with Pizzazz!
- [visual-studio-code](https://formulae.brew.sh/formula/visual-studio-code) : VSCode IDE and text editor
- [python3](https://formulae.brew.sh/formula/python) : Python 3
- [pyenv](https://formulae.brew.sh/formula/pyenv) : Python environment manager
- [iterm2](https://formulae.brew.sh/formula/iterm2) : Terminal replacement with better ASCII character display
- [wget](https://formulae.brew.sh/formula/wget) : Tools to get stuff
- [node](https://formulae.brew.sh/formula/node) : Node Development tools (includes npm)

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
- [lastpass-cli](https://formulae.brew.sh/formula/lastpass-cli) : Command line tools for LastPass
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
- LastPass Password Manager
- Microsoft Remote Desktop

## Common Settings

- Require password as soon as screensaver or sleep mode starts
- Show filename extensions by default
- Enable tap-to-click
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