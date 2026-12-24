#!/usr/bin/env bash
set -Eeuo pipefail

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ -n "${CONTAINER_ID:-}" || -f /.dockerenv || -f /run/.containerenv ]] ||
    die "This script may only run inside a container, never on the SteamOS host."
[[ $EUID -eq 0 ]] || die "Run this script with sudo -A inside the container."

[[ -r /etc/os-release ]] || die "Could not determine the container distribution."
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "ubuntu" && "${VERSION_ID:-}" == "24.04" ]] ||
    die "This experimental script configures Ubuntu 24.04 only."
[[ "$(dpkg --print-architecture)" == "amd64" ]] ||
    die "Only the amd64 container architecture is configured."

readonly MS_KEY="/usr/share/keyrings/microsoft.gpg"
readonly MS_REPO="/etc/apt/sources.list.d/microsoft-steamos-intune.list"
readonly EDGE_REPO="/etc/apt/sources.list.d/microsoft-edge.list"
readonly TEMP_DIR="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_DIR"' EXIT

printf 'This installs Microsoft Intune, Edge, and GNOME Keyring inside the container.\n'
printf 'SteamOS is not modified. This does not make SteamOS managed or compliant.\n'

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y ca-certificates curl gpg

curl -fsSL https://packages.microsoft.com/keys/microsoft.asc |
    gpg --dearmor --output "$TEMP_DIR/microsoft.gpg"

cat >"$TEMP_DIR/microsoft-steamos-intune.list" <<'EOF'
deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/24.04/prod noble main
EOF
cat >"$TEMP_DIR/microsoft-edge.list" <<'EOF'
deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/edge stable main
EOF

for pair in \
    "$MS_KEY:$TEMP_DIR/microsoft.gpg" \
    "$MS_REPO:$TEMP_DIR/microsoft-steamos-intune.list" \
    "$EDGE_REPO:$TEMP_DIR/microsoft-edge.list"; do
    target="${pair%%:*}"
    expected="${pair#*:}"
    if [[ -e "$target" ]] && ! cmp -s "$target" "$expected"; then
        die "Existing file differs; nothing was overwritten: $target"
    fi
done

install -d -m 0755 /usr/share/keyrings
[[ -e "$MS_KEY" ]] || install -o root -g root -m 0644 "$TEMP_DIR/microsoft.gpg" "$MS_KEY"
[[ -e "$MS_REPO" ]] || install -o root -g root -m 0644 "$TEMP_DIR/microsoft-steamos-intune.list" "$MS_REPO"
[[ -e "$EDGE_REPO" ]] || install -o root -g root -m 0644 "$TEMP_DIR/microsoft-edge.list" "$EDGE_REPO"

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    dbus-x11 \
    gnome-keyring \
    seahorse \
    microsoft-edge-stable \
    intune-portal

printf '\nPackage installation complete.\n'
printf 'First configure an encrypted GNOME Keyring collection named "login"; see docs/INSTALLATION.md.\n'
printf 'Then run scripts/enable-agent-timer.sh as the regular container user.\n'
