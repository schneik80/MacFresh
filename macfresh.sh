#!/bin/zsh
# MacFresh - set up a new Mac.
# Run as your normal user, NOT with sudo. Safe to run again.

if [[ $EUID -eq 0 ]]; then
    echo "Do not run this script with sudo. Homebrew refuses to run as root," >&2
    echo "and settings would be applied to root instead of your account." >&2
    exit 1
fi

# Options
DRY_RUN=0
for arg in "$@"; do
    case $arg in
        -n|--dry-run)
            DRY_RUN=1
            ;;
        -h|--help)
            echo "Usage: macfresh.sh [--dry-run] [--help]"
            echo "  -n, --dry-run   Show what would be done without changing anything"
            echo "  -h, --help      Show this help"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg (try --help)" >&2
            exit 1
            ;;
    esac
done

# Folder this script lives in (must be read here; inside a function $0 is the function name).
# Left empty when the script was not started from a file, as with the one-line install.
SCRIPT_DIR=""
if [[ -f ${0:A} ]]; then
    SCRIPT_DIR=${0:A:h}
fi

# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------

# Colours only when writing to a terminal, and never when NO_COLOR is set
if [[ -t 1 && -z $NO_COLOR ]]; then
    BOLD=$'\e[1m'
    DIM=$'\e[2m'
    RED=$'\e[31m'
    GREEN=$'\e[32m'
    YELLOW=$'\e[33m'
    BLUE=$'\e[34m'
    RESET=$'\e[0m'
else
    BOLD="" DIM="" RED="" GREEN="" YELLOW="" BLUE="" RESET=""
fi

# Everything reported during the run, grouped for the summary at the end
DONE=()
SKIPPED=()
TODO=()
FAILED=()

STEP_NUM=0
STEP_TOTAL=0

# Set once Homebrew is really installed and loaded (stays 0 in a dry run on a Mac without it)
HAVE_BREW=0

# Numbered header for each step
step() {
    STEP_NUM=$((STEP_NUM + 1))
    printf '\n%s\n' "${BOLD}${BLUE}[${STEP_NUM}/${STEP_TOTAL}] $1${RESET}"
}

# Something was done (or, in a dry run, would be done)
ok() {
    DONE+=("$1")
    if (( DRY_RUN )); then
        printf '%s\n' "  ${GREEN}○${RESET} $1 ${DIM}(dry run)${RESET}"
    else
        printf '%s\n' "  ${GREEN}✓${RESET} $1"
    fi
}

# Nothing to do, it was already in place
skip() {
    SKIPPED+=("$1")
    printf '%s\n' "  ${DIM}– $1${RESET}"
}

# Something you need to finish by hand
todo() {
    TODO+=("$1")
    printf '%s\n' "  ${YELLOW}! $1${RESET}"
}

# Something went wrong
fail() {
    FAILED+=("$1")
    printf '%s\n' "  ${RED}✗ $1${RESET}"
}

# Plain progress note, not part of the summary
note() {
    printf '%s\n' "  ${DIM}$1${RESET}"
}

# Cannot continue
die() {
    printf '%s\n' "${RED}${BOLD}$1${RESET}" >&2
    exit 1
}

# Run a command that changes something. In a dry run, print it instead.
run() {
    if (( DRY_RUN )); then
        print -r -- "  ${DIM}would run: ${(q-)@}${RESET}"
        return 0
    fi
    "$@"
}

# True if a command is available. A dry run assumes the earlier steps installed it.
have() {
    (( DRY_RUN )) || command -v "$1" &>/dev/null
}

# Run a command and report it: try "Description" command args...
try() {
    local description=$1
    shift
    if run "$@"; then
        ok "$description"
    else
        fail "$description"
    fi
}

# Wait for a single key press
pause() {
    if (( DRY_RUN )); then
        note "would wait for a key: $1"
        return 0
    fi
    read -s -k 1 "?  ${BOLD}$1${RESET}"
    echo
}

# Ask a yes/no question; anything but y means no
confirm() {
    if (( DRY_RUN )); then
        note "would ask: $1 (a dry run answers no)"
        return 1
    fi
    read -q "?  ${BOLD}$1 [y/N]${RESET} "
    local answer=$?
    echo
    return $answer
}

# Clone a repo unless the destination already exists
clone_once() {
    if [[ -d $2 ]]; then
        skip "${2:t} already cloned"
    else
        try "Clone ${2:t}" git clone --quiet "$1" "$2"
    fi
}

# Append a line to a file unless it is already there
add_line() {
    grep -qxF -- "$1" "$2" 2>/dev/null && return 0
    if (( DRY_RUN )); then
        note "would add to $2: $1"
    else
        echo "$1" >> "$2"
    fi
}

# Write standard input to a file: write_file PATH
write_file() {
    if (( DRY_RUN )); then
        note "would write $1"
        cat > /dev/null
    else
        mkdir -p "${1:h}" && cat > "$1"
    fi
}

# Print one group of the summary: print_group COLOUR "Title" items...
print_group() {
    local colour=$1 title=$2 item
    shift 2
    (( $# )) || return 0
    printf '\n%s\n' "${BOLD}${colour}${title} ($#)${RESET}"
    for item in "$@"; do
        printf '%s\n' "  ${colour}•${RESET} $item"
    done
}

# ---------------------------------------------------------------------------
# Steps
# ---------------------------------------------------------------------------

install_xcode() {
    if xcode-select -p &>/dev/null; then
        skip "Xcode command line tools already installed"
        return
    fi

    if (( DRY_RUN )); then
        ok "Xcode command line tools installed"
        return
    fi

    xcode-select --install
    note "Finish the install in the dialog that opened. Waiting... (press q to give up)"
    local key
    until xcode-select -p &>/dev/null; do
        # Check every 5 seconds, and let q break out if the dialog was cancelled
        if read -s -t 5 -k 1 key && [[ $key == q ]]; then
            die "Xcode command line tools are required, cannot continue."
        fi
    done
    ok "Xcode command line tools installed"
}

# Print the path to brew, wherever Homebrew put it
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

install_homebrew() {
    local installer
    if BREW=$(find_brew); then
        eval "$("$BREW" shellenv)"
        HAVE_BREW=1
        skip "Homebrew already installed"
        try "Update Homebrew" brew update
        try "Upgrade installed packages" brew upgrade
    elif (( DRY_RUN )); then
        # Assume the usual Apple Silicon location for the rest of the dry run
        BREW=/opt/homebrew/bin/brew
        ok "Homebrew installed"
    else
        installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) \
            || die "Could not download the Homebrew installer, cannot continue."
        /bin/bash -c "$installer"
        BREW=$(find_brew) || die "Homebrew install failed, cannot continue."
        eval "$("$BREW" shellenv)"
        HAVE_BREW=1
        ok "Homebrew installed"
    fi

    # Make brew available in future shells
    add_line "eval \"\$($BREW shellenv)\"" ~/.zprofile
}

install_oh_my_zsh() {
    if [[ -d ~/.oh-my-zsh ]]; then
        skip "Oh My Zsh already installed"
        return
    fi

    if (( DRY_RUN )); then
        ok "Oh My Zsh installed"
        return
    fi

    local installer
    if ! installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh); then
        fail "Download the Oh My Zsh installer"
        return
    fi

    # --unattended stops the installer from switching into a new shell mid-script
    sh -c "$installer" "" --unattended
    if [[ -d ~/.oh-my-zsh ]]; then
        ok "Oh My Zsh installed"
    else
        fail "Install Oh My Zsh"
    fi
}

install_apps() {
    local brewfile="$SCRIPT_DIR/Brewfile" missing line

    if [[ -z $SCRIPT_DIR || ! -f $brewfile ]]; then
        # No Brewfile alongside the script, so fetch the one that goes with it
        brewfile=$(mktemp)
        curl -fsSL https://raw.githubusercontent.com/schneik80/MacFresh/main/Brewfile -o "$brewfile" \
            || die "Could not download the Brewfile, cannot continue."
        note "Brewfile downloaded from GitHub"
    fi

    # mas can only install apps already purchased with the signed-in Apple ID
    pause "Sign in to the App Store app, then press any key to continue..."

    if (( DRY_RUN )); then
        # Nothing is installed; with Homebrew present, ask it what is missing
        note "would run: brew bundle install --file=$brewfile"
        if (( HAVE_BREW )); then
            missing=$(brew bundle check --verbose --file="$brewfile" 2>&1 | grep '^→')
            if [[ -n $missing ]]; then
                while IFS= read -r line; do
                    note "would install: ${line#→ }"
                done <<< "$missing"
                ok "Missing Brewfile entries installed"
            else
                skip "Everything in the Brewfile already installed"
            fi
        else
            ok "All $(grep -cE '^(tap|brew|cask|mas) ' "$brewfile") Brewfile entries installed"
        fi
        return
    fi

    # brew bundle keeps going past a failed entry; afterwards list whatever is still missing
    if brew bundle install --file="$brewfile"; then
        ok "Everything in the Brewfile installed"
    else
        missing=$(brew bundle check --verbose --file="$brewfile" 2>&1 | grep '^→')
        if [[ -n $missing ]]; then
            while IFS= read -r line; do
                fail "Brewfile: ${line#→ }"
            done <<< "$missing"
        else
            fail "brew bundle reported errors, see the output above"
        fi
    fi

    brew cleanup --quiet
}

configure_git() {
    local name email

    # Ask for identity only if it is not already set
    if [[ -n $(git config --global user.name) ]]; then
        skip "Git user name already set"
    elif (( DRY_RUN )); then
        note "would ask for your git user name"
    else
        read "name?  ${BOLD}Git user name:${RESET} "
        if [[ -n $name ]]; then
            try "Set git user name" git config --global user.name "$name"
        else
            todo "Set your git name: git config --global user.name \"Your Name\""
        fi
    fi
    if [[ -n $(git config --global user.email) ]]; then
        skip "Git email already set"
    elif (( DRY_RUN )); then
        note "would ask for your git email"
    else
        read "email?  ${BOLD}Git email:${RESET} "
        if [[ -n $email ]]; then
            try "Set git email" git config --global user.email "$email"
        else
            todo "Set your git email: git config --global user.email you@example.com"
        fi
    fi

    run git config --global help.autocorrect 1
    # Use a sensible editor for git commit messages
    run git config --global core.editor "nano"
    run git config --global init.defaultBranch main
    run git config --global pull.rebase true
    ok "Git defaults set"

    # Show diffs with delta
    if have delta; then
        run git config --global core.pager delta
        run git config --global interactive.diffFilter "delta --color-only"
        run git config --global delta.navigate true
        run git config --global merge.conflictStyle zdiff3
        ok "delta set as the git pager"
    else
        fail "Set delta as the git pager (delta is not installed)"
    fi

    # Create source folder
    run mkdir -p ~/Source
}

setup_ssh_github() {
    local ssh_key=~/.ssh/id_ed25519

    if [[ -f $ssh_key ]]; then
        skip "SSH key already exists"
    else
        run mkdir -p ~/.ssh
        run chmod 700 ~/.ssh
        note "ssh-keygen will ask for a passphrase"
        try "Create SSH key" ssh-keygen -t ed25519 -C "$(git config --global user.email)" -f "$ssh_key"
    fi

    # A dry run carries on as if the key had just been created
    if [[ -f $ssh_key ]] || (( DRY_RUN )); then
        # Keep the passphrase in the macOS keychain
        if ! grep -q 'UseKeychain' ~/.ssh/config 2>/dev/null; then
            if (( DRY_RUN )); then
                note "would add a keychain block to ~/.ssh/config"
            else
                printf 'Host *\n  AddKeysToAgent yes\n  UseKeychain yes\n  IdentityFile ~/.ssh/id_ed25519\n' >> ~/.ssh/config
                chmod 600 ~/.ssh/config
            fi
        fi
        try "Add SSH key to the keychain" ssh-add --apple-use-keychain "$ssh_key"
    fi

    if ! have gh; then
        fail "Sign in to GitHub (gh is not installed)"
    elif gh auth status &>/dev/null; then
        skip "Already signed in to GitHub"
    else
        note "Choose SSH as the protocol and gh will offer to upload the key"
        if run gh auth login; then
            ok "Signed in to GitHub"
        else
            todo "Sign in to GitHub: gh auth login"
        fi
    fi
}

configure_shell() {
    # Each line is only ever added once
    add_line 'alias top="btop"' ~/.zshrc
    # eza in place of ls and la
    add_line 'alias ls="eza"' ~/.zshrc
    add_line 'alias la="eza -la"' ~/.zshrc
    # fzf key bindings and completion
    add_line 'source <(fzf --zsh)' ~/.zshrc
    # zoxide takes over cd (z) and adds cdi (zi); it must stay the last line
    add_line 'eval "$(zoxide init zsh --cmd cd)"' ~/.zshrc
    ok "Aliases, fzf and zoxide set in ~/.zshrc"

    # zsh plugins only make sense if Oh My Zsh is actually there
    if [[ ! -d ~/.oh-my-zsh ]]; then
        if (( DRY_RUN )); then
            # Oh My Zsh would exist by now in a real run
            ok "zsh plugins cloned and enabled"
        else
            fail "Install zsh plugins (Oh My Zsh is not installed)"
        fi
        return
    fi

    local plugins="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
    clone_once https://github.com/zsh-users/zsh-autosuggestions "$plugins/zsh-autosuggestions"
    clone_once https://github.com/zsh-users/zsh-syntax-highlighting.git "$plugins/zsh-syntax-highlighting"

    if grep -q 'zsh-autosuggestions' ~/.zshrc 2>/dev/null; then
        skip "zsh plugins already enabled"
    elif grep -q '^plugins=(git)$' ~/.zshrc 2>/dev/null; then
        try "Enable zsh plugins" \
            sed -i '' 's/^plugins=(git)$/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc
    else
        todo "Add zsh-autosuggestions and zsh-syntax-highlighting to plugins=(...) in ~/.zshrc"
    fi
}

configure_fonts() {
    # Zed: only write settings if there are none, never overwrite yours
    local zed_settings=~/.config/zed/settings.json
    if [[ ! -f $zed_settings ]]; then
        write_file "$zed_settings" <<'ZED'
{
  "buffer_font_family": "Fira Code",
  "terminal": {
    "font_family": "Fira Code"
  }
}
ZED
        ok "Fira Code set in Zed"
    elif grep -q 'Fira Code' "$zed_settings"; then
        skip "Fira Code already set in Zed"
    else
        todo "Set buffer_font_family to \"Fira Code\" in $zed_settings (file already exists)"
    fi

    # iTerm2 picks this profile up automatically; it inherits everything else from the default profile
    local iterm_profiles=~/Library/Application\ Support/iTerm2/DynamicProfiles
    local iterm_guid="FC4A4EB5-E7E0-4FEB-AA30-B22969F7B9D0"
    if [[ -f $iterm_profiles/macfresh.json ]]; then
        skip "iTerm2 MacFresh profile already exists"
    else
        write_file "$iterm_profiles/macfresh.json" <<ITERM
{
  "Profiles": [
    {
      "Name": "MacFresh",
      "Guid": "$iterm_guid",
      "Normal Font": "FiraCode-Regular 13",
      "ASCII Ligatures": true
    }
  ]
}
ITERM
        run defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$iterm_guid"
        ok "Fira Code set in a MacFresh iTerm2 profile"
    fi
}

configure_macos() {
    # --- Keyboard, trackpad and typing ---
    # Enable tap-to-click on the built-in trackpad and on Bluetooth trackpads
    run defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
    run defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
    run defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

    # Full keyboard access for all controls (e.g. enable Tab in modal dialogs)
    run defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

    # Fast key repeat (press-and-hold accents stay on, so this applies to arrows, delete, etc.)
    run defaults write NSGlobalDomain KeyRepeat -int 2
    run defaults write NSGlobalDomain InitialKeyRepeat -int 15

    # Turn off autocorrect, smart quotes and smart dashes
    run defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
    run defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
    run defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

    # --- Finder ---
    # Show filename extensions
    run defaults write NSGlobalDomain AppleShowAllExtensions -bool true

    # Path bar, status bar, search the current folder, folders on top, show ~/Library
    run defaults write com.apple.finder ShowPathbar -bool true
    run defaults write com.apple.finder ShowStatusBar -bool true
    run defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
    run defaults write com.apple.finder _FXSortFoldersFirst -bool true
    run chflags nohidden ~/Library

    # Show icons for hard drives, servers, and removable media on the desktop
    run defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true

    # Use column view in all Finder windows
    run defaults write com.apple.finder FXPreferredViewStyle Clmv

    # Avoid creating .DS_Store files on network volumes
    run defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

    # --- Dock and Mission Control ---
    # Auto-hide the Dock with no delay
    run defaults write com.apple.dock autohide -bool true
    run defaults write com.apple.dock autohide-delay -float 0
    run defaults write com.apple.dock autohide-time-modifier -float 0

    # Hide recent apps in the Dock
    run defaults write com.apple.dock show-recents -bool false

    # Speed up Mission Control animations and group windows by application
    run defaults write com.apple.dock expose-animation-duration -float 0.1
    run defaults write com.apple.dock "expose-group-by-app" -bool true

    # --- Save, print and screenshots ---
    # Expand the save and print panels
    run defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
    run defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
    run defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

    # Quit the printer app once the print jobs complete
    run defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true

    # Save screenshots to ~/Screenshots instead of the Desktop
    run mkdir -p ~/Screenshots
    run defaults write com.apple.screencapture location -string "$HOME/Screenshots"

    # --- Display and backups ---
    # Subpixel font rendering on non-Apple LCDs
    run defaults write NSGlobalDomain AppleFontSmoothing -int 2

    # Stop Time Machine from offering new hard drives as backup volumes
    run defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

    ok "macOS preferences applied"

    # Optionally start with an empty Dock (asked every run, default is no)
    if confirm "Remove all pinned apps from the Dock?"; then
        run defaults write com.apple.dock persistent-apps -array
        ok "Dock cleared"
    fi

    # Restart Finder, Dock and the menu bar so the new settings take effect
    run killall Finder Dock SystemUIServer 2>/dev/null
}

configure_security() {
    note "These need administrator rights, so sudo will ask for your password"

    try "Turn on the firewall" \
        sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on

    # Allow Touch ID for sudo (sudo_local survives macOS updates)
    if [[ -f /etc/pam.d/sudo_local ]]; then
        skip "/etc/pam.d/sudo_local already exists, left alone"
    elif [[ -f /etc/pam.d/sudo_local.template ]]; then
        try "Enable Touch ID for sudo" \
            sudo sh -c 'echo "auth       sufficient     pam_tid.so" > /etc/pam.d/sudo_local'
    else
        fail "Enable Touch ID for sudo (this macOS version has no sudo_local support)"
    fi
}

set_default_apps() {
    if ! have duti; then
        fail "Set Zed as the default editor (duti is not installed)"
        return
    fi

    # Open markdown, diagrams, scripts and CNC files in Zed
    local ext problems=0
    for ext in .md .mmd .mermaid .dot .sh .py .xml .nc .gcode; do
        if ! run duti -s dev.zed.Zed "$ext" all; then
            fail "Set Zed as the default app for $ext"
            problems=1
        fi
    done
    (( problems )) || ok "Zed set as the default app for code and markdown files"
}

print_summary() {
    printf '\n%s\n' "${BOLD}${BLUE}Summary${RESET}"
    if (( DRY_RUN )); then
        print_group "$GREEN" "Would do" "${DONE[@]}"
    else
        print_group "$GREEN" "Done" "${DONE[@]}"
    fi
    print_group "$DIM" "Already in place" "${SKIPPED[@]}"
    print_group "$YELLOW" "To do by hand" "${TODO[@]}"
    print_group "$RED" "Failed" "${FAILED[@]}"

    echo
    if (( DRY_RUN )); then
        printf '%s\n' "${BOLD}Dry run finished. Nothing was changed.${RESET}"
        return
    fi
    if (( ${#FAILED[@]} )); then
        printf '%s\n' "${BOLD}${RED}Setup finished with ${#FAILED[@]} problem(s).${RESET} Fix them and run the script again."
    elif (( ${#TODO[@]} )); then
        printf '%s\n' "${BOLD}${YELLOW}Setup completed, with ${#TODO[@]} thing(s) left to do by hand.${RESET}"
    else
        printf '%s\n' "${BOLD}${GREEN}Setup completed!${RESET}"
    fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

# Function to run, then the title shown for it. Comment out a pair to skip that step.
STEPS=(
    install_xcode       "Xcode command line tools"
    install_homebrew    "Homebrew"
    install_oh_my_zsh   "Oh My Zsh"
    install_apps        "Apps from the Brewfile"
    configure_git       "Git"
    setup_ssh_github    "SSH key and GitHub"
    configure_shell     "Shell profile"
    configure_fonts     "Editor and terminal font"
    configure_macos     "macOS preferences"
    configure_security  "Security settings"
    set_default_apps    "Default apps"
)
STEP_TOTAL=$(( ${#STEPS[@]} / 2 ))

if (( DRY_RUN )); then
    printf '%s\n' "${BOLD}MacFresh${RESET} ${YELLOW}- DRY RUN, nothing will be changed${RESET}"
else
    printf '%s\n' "${BOLD}MacFresh${RESET} ${DIM}- setting up this Mac${RESET}"
fi

for (( i = 1; i < ${#STEPS[@]}; i += 2 )); do
    step "${STEPS[i+1]}"
    "${STEPS[i]}"
done

print_summary

pause "Press any key to finish..."

# System info
command -v fastfetch &>/dev/null && fastfetch
