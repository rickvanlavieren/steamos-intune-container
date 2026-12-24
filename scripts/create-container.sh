#!/usr/bin/env bash
set -Eeuo pipefail

readonly NAME="steam-intune"
readonly IMAGE="docker.io/library/ubuntu:24.04"

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ $EUID -ne 0 ]] || die "Run this script as your regular SteamOS user, not as root."
[[ -n "${HOME:-}" && "$HOME" != "/" ]] || die "Could not safely determine your home directory."
readonly CONTAINER_HOME="${HOME}/.local/share/distrobox/${NAME}-home"
command -v distrobox >/dev/null 2>&1 || die "Distrobox is unavailable. Install or enable it using a SteamOS-supported method."
command -v df >/dev/null 2>&1 || die "The df command is required to check available storage."
command -v podman >/dev/null 2>&1 || command -v docker >/dev/null 2>&1 ||
    die "Neither Podman nor Docker is available as a container runtime."

[[ -r /etc/os-release ]] || die "Could not determine the host distribution."
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "steamos" ]] || die "This script is intended for SteamOS only."
case "${XDG_CURRENT_DESKTOP:-}:${KDE_FULL_SESSION:-}" in
    *KDE*|*Plasma*|*:true) ;;
    *) die "Switch to Desktop Mode and run this script from the KDE Plasma session." ;;
esac

host_arch="$(uname -m)"
[[ "$host_arch" == "x86_64" ]] || die "This experimental setup is intended for x86_64 only; found: $host_arch."

existing_boxes="$(distrobox list)" || die "Could not check existing Distrobox containers; nothing was changed."
if grep -Eq "(^|[[:space:]])${NAME}([[:space:]]|$)" <<<"$existing_boxes"; then
    die "Distrobox '${NAME}' already exists. Nothing was changed; use or remove that container manually."
fi

[[ ! -e "$CONTAINER_HOME" ]] || die "The separate container home already exists: $CONTAINER_HOME. Nothing was changed."

available_kb="$(df -Pk "$HOME" | awk 'NR == 2 { print $4 }')"
[[ "$available_kb" =~ ^[0-9]+$ ]] || die "Could not determine available storage in $HOME."
available_gb=$((available_kb / 1024 / 1024))

printf 'SteamOS Intune test container\n'
printf '  SteamOS:          %s\n' "${PRETTY_NAME:-unknown}"
printf '  Architecture:     %s\n' "$host_arch"
printf '  Image:            %s\n' "$IMAGE"
printf '  Container name:   %s\n' "$NAME"
printf '  Separate home:    %s\n' "$CONTAINER_HOME"
printf '  Free space:       approximately %s GiB\n' "$available_gb"
printf '\n'
printf 'This creates a new container and a directory in your home folder.\n'
printf 'It does not change SteamOS system packages. Distrobox does share host resources\n'
printf 'and is not a strong security boundary. Microsoft does not support this setup.\n'
if (( available_kb < 15 * 1024 * 1024 )); then
    printf 'Warning: less than 15 GiB is available; the image and packages may need additional space.\n'
fi
read -r -p "Create this new container? [y/N] " answer
[[ "$answer" == "y" || "$answer" == "Y" ]] || die "Aborted; nothing was created."

distrobox create \
    --name "$NAME" \
    --image "$IMAGE" \
    --home "$CONTAINER_HOME" \
    --init \
    --additional-packages "systemd libpam-systemd pipewire-audio-client-libraries"

printf '\nContainer created. The separate home is retained at:\n%s\n' "$CONTAINER_HOME"
printf 'Next: run scripts/install-intune.sh inside Distrobox; see docs/INSTALLATION.md.\n'
