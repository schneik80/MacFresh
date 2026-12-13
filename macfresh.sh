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

# Ask a yes/no question; anything but y means no
confirm() {
    read -q "?$1 [y/N] "
    local answer=$?
    echo
    return $answer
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

#Install everything listed in the Brewfile
echo "=== Installing apps from the Brewfile ==="
BREWFILE="${0:A:h}/Brewfile"
if [[ ! -f $BREWFILE ]]; then
    #Script was copied on its own, so fetch the Brewfile that goes with it
    BREWFILE=$(mktemp)
    curl -fsSL https://raw.githubusercontent.com/schneik80/MacFresh/main/Brewfile -o "$BREWFILE" \
        || { echo "Could not download the Brewfile, cannot continue." >&2; exit 1; }
fi

#mas can only install apps already purchased with the signed-in Apple ID
pause "Sign in to the App Store app, then press any key to continue..."

#brew bundle keeps going past a failed entry; afterwards list whatever is still missing
if ! brew bundle install --file="$BREWFILE"; then
    missing=$(brew bundle check --verbose --file="$BREWFILE" 2>&1 | grep '^→')
    if [[ -n $missing ]]; then
        while IFS= read -r line; do
            FAILED+=("Brewfile: ${line#→ }")
        done <<< "$missing"
    else
        FAILED+=("brew bundle reported errors, see the output above")
    fi
fi
echo "=== Apps installed ==="

#Configure Git
echo "=== Configuring Git ==="
#Ask for identity only if it is not already set
if [[ -z $(git config --global user.name) ]]; then
    read "?Git user name: " GIT_NAME
    [[ -n $GIT_NAME ]] && git config --global user.name "$GIT_NAME"
fi
if [[ -z $(git config --global user.email) ]]; then
    read "?Git email: " GIT_EMAIL
    [[ -n $GIT_EMAIL ]] && git config --global user.email "$GIT_EMAIL"
fi
git config --global help.autocorrect 1
#Use a sensible editor for git commit messages
git config --global core.editor "nano"
git config --global init.defaultBranch main
git config --global pull.rebase true
#Show diffs with delta
if command -v delta &>/dev/null; then
    git config --global core.pager delta
    git config --global interactive.diffFilter "delta --color-only"
    git config --global delta.navigate true
    git config --global merge.conflictStyle zdiff3
fi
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

#Create an SSH key and sign in to GitHub
echo "=== Setting up SSH and GitHub ==="
SSH_KEY=~/.ssh/id_ed25519
if [[ -f $SSH_KEY ]]; then
    echo "SSH key already exists"
else
    mkdir -p ~/.ssh && chmod 700 ~/.ssh
    #ssh-keygen asks for a passphrase
    ssh-keygen -t ed25519 -C "$(git config --global user.email)" -f "$SSH_KEY" \
        || FAILED+=("create SSH key")
fi
if [[ -f $SSH_KEY ]]; then
    #Keep the passphrase in the macOS keychain
    if ! grep -q 'UseKeychain' ~/.ssh/config 2>/dev/null; then
        printf 'Host *\n  AddKeysToAgent yes\n  UseKeychain yes\n  IdentityFile ~/.ssh/id_ed25519\n' >> ~/.ssh/config
        chmod 600 ~/.ssh/config
    fi
    ssh-add --apple-use-keychain "$SSH_KEY" || FAILED+=("add SSH key to the keychain")
fi
if ! command -v gh &>/dev/null; then
    FAILED+=("GitHub sign-in (gh is not installed)")
elif gh auth status &>/dev/null; then
    echo "Already signed in to GitHub"
else
    #Choose SSH as the protocol and gh will offer to upload the key above
    gh auth login || FAILED+=("GitHub sign-in (run: gh auth login)")
fi
echo "=== SSH and GitHub complete ==="

#Configure future shells (each line is only added once)
echo "=== Configuring shell profile ==="
add_line 'alias top="btop"' ~/.zshrc
#eza in place of ls and la
add_line 'alias ls="eza"' ~/.zshrc
add_line 'alias la="eza -la"' ~/.zshrc
#fzf key bindings and completion
add_line 'source <(fzf --zsh)' ~/.zshrc
#zoxide takes over cd (z) and adds cdi (zi); it must stay the last line
add_line 'eval "$(zoxide init zsh --cmd cd)"' ~/.zshrc
echo "=== Shell profile complete ==="

#Use Fira Code in Zed and iTerm2
echo "=== Setting editor and terminal font ==="
ZED_SETTINGS=~/.config/zed/settings.json
if [[ ! -f $ZED_SETTINGS ]]; then
    mkdir -p ~/.config/zed
    cat > "$ZED_SETTINGS" <<'ZED'
{
  "buffer_font_family": "Fira Code",
  "terminal": {
    "font_family": "Fira Code"
  }
}
ZED
elif ! grep -q 'Fira Code' "$ZED_SETTINGS"; then
    FAILED+=("Zed font: $ZED_SETTINGS already exists, set buffer_font_family to \"Fira Code\" yourself")
fi

#iTerm2 picks this profile up automatically; it inherits everything else from the default profile
ITERM_PROFILES=~/Library/Application\ Support/iTerm2/DynamicProfiles
ITERM_GUID="FC4A4EB5-E7E0-4FEB-AA30-B22969F7B9D0"
if [[ ! -f $ITERM_PROFILES/macfresh.json ]]; then
    mkdir -p "$ITERM_PROFILES"
    cat > "$ITERM_PROFILES/macfresh.json" <<ITERM
{
  "Profiles": [
    {
      "Name": "MacFresh",
      "Guid": "$ITERM_GUID",
      "Normal Font": "FiraCode-Regular 13",
      "ASCII Ligatures": true
    }
  ]
}
ITERM
    defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$ITERM_GUID"
fi
echo "=== Font complete ==="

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

# Fast key repeat (press-and-hold accents stay on, so this applies to arrows, delete, etc.)
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Turn off autocorrect, smart quotes and smart dashes
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Finder: path bar, status bar, search the current folder, folders on top, show ~/Library
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder _FXSortFoldersFirst -bool true
chflags nohidden ~/Library

# Save screenshots to ~/Screenshots instead of the Desktop
mkdir -p ~/Screenshots
defaults write com.apple.screencapture location -string "$HOME/Screenshots"

# Hide recent apps in the Dock
defaults write com.apple.dock show-recents -bool false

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

# Optionally start with an empty Dock (asked every run, default is no)
if confirm "Remove all pinned apps from the Dock?"; then
    defaults write com.apple.dock persistent-apps -array
fi

#Restart Finder, Dock and the menu bar so the new settings take effect
killall Finder Dock SystemUIServer 2>/dev/null

#These two need administrator rights, so sudo will ask for your password
echo "=== Applying security settings (sudo) ==="
# Turn on the firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on \
    || FAILED+=("enable firewall")

# Allow Touch ID for sudo (sudo_local survives macOS updates)
if [[ -f /etc/pam.d/sudo_local ]]; then
    echo "/etc/pam.d/sudo_local already exists, leaving it alone"
elif [[ -f /etc/pam.d/sudo_local.template ]]; then
    echo "auth       sufficient     pam_tid.so" | sudo tee /etc/pam.d/sudo_local >/dev/null \
        || FAILED+=("Touch ID for sudo")
else
    FAILED+=("Touch ID for sudo (this macOS version has no sudo_local support)")
fi

# Set Outlook to be default mail client
# pip install pyobjc-framework-CoreServices
# python3
# from CoreServices import LSSetDefaultHandlerForURLScheme
# LSSetDefaultHandlerForURLScheme("mailto", "com.microsoft.Outlook")
# exit()

# set Zed for markdown and python
if command -v duti &>/dev/null; then
    for ext in .md .mmd .mermaid .dot .sh .py .xml .nc .gcode; do
        duti -s dev.zed.Zed "$ext" all || FAILED+=("duti $ext")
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
