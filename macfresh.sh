#!/bin/zsh
# MacFresh - set up a new Mac. Run as your normal user, NOT with sudo.

if [[ $EUID -eq 0 ]]; then
    echo "Do not run this script with sudo. Homebrew refuses to run as root," >&2
    echo "and settings would be applied to root instead of your account." >&2
    exit 1
fi

# Anything that fails is collected here and reported at the end
FAILED=()

pause() {
    read -s -k 1 "?$1"
    echo
}

# Install packages one at a time so a single bad name can't block the rest
brew_install() {
    local pkg
    for pkg in "$@"; do
        brew install "$pkg" || FAILED+=("brew install $pkg")
    done
}

# Clone a repo unless the destination already exists
clone_once() {
    if [[ -d "$2" ]]; then
        echo "$2 already exists, skipping"
    else
        git clone "$1" "$2" || FAILED+=("git clone $1")
    fi
}

# Append a line to a file unless it is already there
add_line() {
    grep -qxF -- "$1" "$2" 2>/dev/null || echo "$1" >> "$2"
}

echo "=== Starting setup ==="

#Install Xcode command line tools
echo "=== Installing Xcode command line tools ==="
if xcode-select -p &>/dev/null; then
    echo "Xcode command line tools already installed"
else
    xcode-select --install
    echo "Waiting for the Xcode command line tools install to finish..."
    until xcode-select -p &>/dev/null; do
        sleep 5
    done
fi
echo "=== Xcode complete ==="

#Check for Homebrew to be present, install if it's missing
echo "=== Check for brew ==="
find_brew() {
    local candidate
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x $candidate ]]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

if BREW=$(find_brew); then
    eval "$("$BREW" shellenv)"
    echo "Updating Homebrew"
    brew update || FAILED+=("brew update")
    brew upgrade || FAILED+=("brew upgrade")
else
    echo "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if ! BREW=$(find_brew); then
        echo "Homebrew install failed, cannot continue." >&2
        exit 1
    fi
    eval "$("$BREW" shellenv)"
fi
#Make brew available in future shells
add_line "eval \"\$($BREW shellenv)\"" ~/.zprofile
echo "=== brew complete ==="

#Install Oh My Zsh
echo "=== Installing Oh My Zsh ==="
if [[ -d ~/.oh-my-zsh ]]; then
    echo "Oh My Zsh already installed"
else
    #--unattended stops the installer from switching into a new shell mid-script
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended \
        || FAILED+=("Oh My Zsh install")
fi
echo "=== Zsh Complete ==="

#Install Development apps
echo "=== Installing DEV apps ==="
DevAPPS=(
    git
    gh
    git-flow
    git-extras
    grip
    glow
    visual-studio-code
    python3
    pyenv
    iterm2
    wget
    node
)

brew_install "${DevAPPS[@]}"
echo "=== Dev apps installed ==="

#Configure Git
echo "=== Configuring Git ==="
git config --global user.name "Kevin Schneider"
git config --global user.email schneik80@gmail.com
git config --global help.autocorrect 1
#Use a sensible editor for git commit messages
git config --global core.editor "nano"
#Clone some zsh tools and enable them (only if Oh My Zsh is actually there)
if [[ -d ~/.oh-my-zsh ]]; then
    ZSH_PLUGINS="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
    clone_once https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGINS/zsh-autosuggestions"
    clone_once https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_PLUGINS/zsh-syntax-highlighting"
    if grep -q 'zsh-autosuggestions' ~/.zshrc 2>/dev/null; then
        echo "zsh plugins already enabled"
    elif grep -q '^plugins=(git)$' ~/.zshrc 2>/dev/null; then
        sed -i '' 's/^plugins=(git)$/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc
    else
        FAILED+=("enable zsh plugins: add zsh-autosuggestions zsh-syntax-highlighting to plugins=(...) in ~/.zshrc")
    fi
else
    FAILED+=("zsh plugins (Oh My Zsh is not installed)")
fi
#Create source folder
mkdir -p ~/Source
echo "=== Git complete ==="

#Install Standard apps
echo "=== Installing general apps ==="
MyAPPS=(
    mas
    google-chrome
    dropbox
    slack
    zoom
    microsoft-office
    drawio
    miro
    transmission
    ffmpeg
    vlc
    discord
    graphviz
    pandoc
    lastpass-cli
    speedtest-cli
    wifi-password
    raspberry-pi-imager
    btop
    nmap
    rename
    fzf
    byobu
    ranger
    tree
    ncdu
    lnav
    ctop
    duti
    lftp
    hstr
    fastfetch
)

brew_install "${MyAPPS[@]}"
echo "=== General apps installed ==="

#Use btop in place of top in future shells
add_line 'alias top="btop"' ~/.zshrc

# Install Mac App Store apps
echo "=== Installing Mac App Store apps ==="
#   1289583905  Pixelmator Pro
#   1563698880  Mirror Magnet
#   1362171212  Caffeinated
#   1225570693  Ulysses
#   457622435  Yoink
#   1130783329  Archiver 3
#   921553264  Screenium 3
#   412529613  Cinch
#   404705039  Graphic
#   639386679  Vector 3
#   1507782672 Pixea image viewer
#   926036361 LastPass Password App
#   1295203466 Microsoft Remote Desktop

MacAPPS=(
    1289583905
    1563698880
    1362171212
    1225570693
    457622435
    1130783329
    921553264
    412529613
    404705039
    639386679
    1507782672
    926036361
    1295203466
)

if command -v mas &>/dev/null; then
    #mas can only install apps already purchased with the signed-in Apple ID
    pause "Sign in to the App Store app, then press any key to continue..."
    for app in "${MacAPPS[@]}"; do
        mas install "$app" || FAILED+=("mas install $app")
    done
else
    FAILED+=("Mac App Store apps (mas is not installed)")
fi
echo "=== Mac App Store apps installed ==="

echo "=== Cleaning up and setting default system settings ==="
brew cleanup

echo "=== Setting macOS preferences ==="
# Require password as soon as screensaver or sleep mode starts
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Show filename extensions by default
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Enable tap-to-click
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# Expanding the save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Automatically quit printer app once the print jobs complete
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

# Enabling full keyboard access for all controls (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Enabling subpixel font rendering on non-Apple LCDs
defaults write NSGlobalDomain AppleFontSmoothing -int 2

# Showing icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true

# Use column view in all Finder windows by default
defaults write com.apple.finder FXPreferredViewStyle Clmv

# Avoiding the creation of .DS_Store files on network volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Speeding up Mission Control animations and grouping windows by application
defaults write com.apple.dock expose-animation-duration -float 0.1
defaults write com.apple.dock "expose-group-by-app" -bool true

# Setting Dock to auto-hide and removing the auto-hiding delay
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0

# Preventing Time Machine from prompting to use new hard drives as backup volume
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

#Restart Finder and Dock so the new settings take effect
killall Finder Dock 2>/dev/null

# Set Outlook to be default mail client
# pip install pyobjc-framework-CoreServices
# python3
# from CoreServices import LSSetDefaultHandlerForURLScheme
# LSSetDefaultHandlerForURLScheme("mailto", "com.microsoft.Outlook")
# exit()

# set vscode for markdown and python
if command -v duti &>/dev/null; then
    for ext in .md .mmd .mermaid .dot .sh .py .xml .nc .gcode; do
        duti -s com.microsoft.VSCode "$ext" all || FAILED+=("duti $ext")
    done
else
    FAILED+=("default app associations (duti is not installed)")
fi

if (( ${#FAILED[@]} )); then
    echo "=== Setup finished with ${#FAILED[@]} problem(s) ==="
    for item in "${FAILED[@]}"; do
        echo "  - $item"
    done
else
    echo "=== Setup completed! ==="
fi

pause "Press any key to continue..."

# System info
command -v fastfetch &>/dev/null && fastfetch
