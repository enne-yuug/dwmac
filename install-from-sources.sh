#!/bin/bash
cd "$(dirname "$0")"
source ./script/setup.sh

rebuild=1
codesign_identity=""
while test $# -gt 0; do
    case $1 in
        --dont-rebuild) rebuild=0; shift ;;
        --codesign-identity) codesign_identity="$2"; shift 2 ;;
        *) echo "Unknown option $1"; exit 1 ;;
    esac
done

if test $rebuild == 1; then
    # With a stable certificate, macOS keeps the Accessibility permission across rebuilds.
    # Ad-hoc signing ("-") makes every build a new app to macOS. See dev-docs/development.md
    if test -z "$codesign_identity"; then
        if security find-identity -p codesigning | grep -q '"dwmac-codesign-certificate"'; then
            codesign_identity="dwmac-codesign-certificate"
        else
            echo "warning: dwmac-codesign-certificate not found, signing ad-hoc." \
                "macOS will ask for Accessibility again after each install. See dev-docs/development.md" > /dev/stderr
            codesign_identity="-"
        fi
    fi
    ./build-release.sh --codesign-identity "$codesign_identity"
fi

PATH="$PATH:$(brew --prefix)/bin"
export PATH

brew list dwmac-dev-user/dwmac-dev-tap/dwmac-dev > /dev/null 2>&1 && brew uninstall dwmac-dev-user/dwmac-dev-tap/dwmac-dev # Compatibility. Drop after a while
brew list hillyu/local-tap/dwmac-dev > /dev/null 2>&1 && brew uninstall hillyu/local-tap/dwmac-dev
brew list dwmac > /dev/null 2>&1 && brew uninstall dwmac
brew list dwmac-local/dev/dwmac-dev > /dev/null 2>&1 && brew uninstall dwmac-local/dev/dwmac-dev

TAP_NAME="dwmac-local/dev"
if ! brew tap | grep -q "^${TAP_NAME}$"; then
    brew tap-new "$TAP_NAME"
fi

TAP_PATH="$(brew --repository "$TAP_NAME")"
mkdir -p "$TAP_PATH/Casks"
cp ./.release/dwmac-dev.rb "$TAP_PATH/Casks/dwmac-dev.rb"

# Override HOMEBREW_CACHE. Otherwise, homebrew refuses to "redownload" the snapshot file
# Maybe there is a better way, I don't know
rm -rf /tmp/dwmac-from-sources-brew-cache
HOMEBREW_CACHE=/tmp/dwmac-from-sources-brew-cache brew install --cask "$TAP_NAME/dwmac-dev"

rm -rf "$(brew --prefix)/Library/Taps/dwmac-dev-user" # Compatibility. Drop after a while
