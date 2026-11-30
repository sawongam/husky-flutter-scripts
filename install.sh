#!/usr/bin/env sh
# Installs husky-flutter-scripts hooks into the Flutter project in the current directory.
#
# Usage (from your Flutter project root):
#   curl -fsSL https://raw.githubusercontent.com/sawongam/husky-flutter-scripts/main/install.sh | sh
#
# Options (env vars):
#   HFS_REF=<branch|tag>   Install hooks from a specific branch or tag (default: main)
#   HFS_LOCAL=<path>       Copy hooks from a local clone instead of downloading

set -eu

REPO_RAW="https://raw.githubusercontent.com/sawongam/husky-flutter-scripts"
REF=${HFS_REF:-main}
HOOKS="commit-msg pre-commit pre-push"

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
fail() { printf '\033[1;31mError:\033[0m %s\n' "$1" >&2; exit 1; }

command -v git >/dev/null 2>&1 || fail "git is not installed."
command -v dart >/dev/null 2>&1 || fail "dart is not installed or not on PATH."
[ -n "${HFS_LOCAL:-}" ] || command -v curl >/dev/null 2>&1 || fail "curl is not installed."

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "Not inside a git repository."
[ -f pubspec.yaml ] || fail "No pubspec.yaml found. Run this from your Flutter project root."

if ! grep -qE '^[[:space:]]+husky:' pubspec.yaml; then
    info "Adding husky to dev_dependencies..."
    dart pub add --dev husky
fi

info "Enabling git hooks..."
dart run husky install

mkdir -p .husky
for hook in $HOOKS; do
    target=".husky/$hook"
    if [ -f "$target" ]; then
        cp "$target" "$target.bak"
        info "Backed up existing $target to $target.bak"
    fi
    info "Installing $hook..."
    if [ -n "${HFS_LOCAL:-}" ]; then
        cp "$HFS_LOCAL/.husky/$hook" "$target" || fail "Could not copy $hook."
    else
        curl -fsSL "$REPO_RAW/$REF/.husky/$hook" -o "$target" || fail "Could not download $hook."
    fi
    chmod +x "$target"
done

info "Done. Hooks installed: $HOOKS"
